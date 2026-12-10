-- A executer apres sudalpes_import_supabase.sql, dans SQL Editor.
-- Ne reimporte ni ne supprime aucune donnee. Reexecution possible.
BEGIN;
CREATE OR REPLACE FUNCTION public.stock_v12_snapshot() RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path=pg_catalog AS $$
BEGIN
 IF NOT EXISTS (SELECT 1 FROM public.utilisateurs_autorises WHERE user_id=auth.uid()) THEN
  RAISE EXCEPTION 'Compte non autorise' USING ERRCODE='42501';
 END IF;
 RETURN jsonb_build_object(
 'articles', (SELECT coalesce(jsonb_agg(to_jsonb(a) ORDER BY a.id),'[]'::jsonb) FROM public.articles a),
 'historique', (SELECT coalesce(jsonb_agg(to_jsonb(h) ORDER BY h.date_utc DESC,h.id DESC),'[]'::jsonb) FROM public.historique_casiers h),
 'metadata', (SELECT coalesce(jsonb_agg(to_jsonb(m) ORDER BY m.cle),'[]'::jsonb) FROM public.metadata m));
END; $$;
-- Une seule transaction par operation. Verrou commun pour eviter les courses entre clients.
CREATE OR REPLACE FUNCTION public.stock_v12_mutation(p_action text, p_id bigint DEFAULT NULL, p_version timestamptz DEFAULT NULL, p_article jsonb DEFAULT NULL, p_group bigint[] DEFAULT NULL) RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog AS $$
DECLARE oldrow public.articles%ROWTYPE; v_marque text; v_reference text; v_casier text; v_designation text; v_quantite text; parts text[]; group_ids bigint[]; reusable bigint; changed integer; v_norm text;
BEGIN
 IF auth.uid() IS NULL OR NOT EXISTS (SELECT 1 FROM public.utilisateurs_autorises WHERE user_id=auth.uid()) THEN
  RAISE EXCEPTION 'Compte non autorise' USING ERRCODE='42501';
 END IF;
 PERFORM pg_advisory_xact_lock(194128, 12);
 IF p_action='untag_all' THEN
   UPDATE public.articles SET nouveau=0 WHERE nouveau=1; GET DIAGNOSTICS changed=ROW_COUNT; RETURN changed;
 ELSIF p_action='untag' THEN
   UPDATE public.articles SET nouveau=0 WHERE id=p_id AND nouveau=1; GET DIAGNOSTICS changed=ROW_COUNT; RETURN changed;
 END IF;
 IF p_action IN ('update','remove') THEN
   SELECT * INTO oldrow FROM public.articles WHERE id=p_id FOR UPDATE;
   IF NOT FOUND OR oldrow.modifie_le IS DISTINCT FROM p_version THEN
     RAISE EXCEPTION 'Article modifie par un autre utilisateur. Actualisez et recommencez.' USING ERRCODE='40001';
   END IF;
 END IF;
 IF p_action='remove' THEN
   IF nullif(btrim(oldrow.casier),'') IS NULL OR EXISTS (SELECT 1 FROM public.articles a WHERE a.id<>p_id AND upper(btrim(a.casier))=upper(btrim(oldrow.casier)) AND (a.reference IS NOT NULL OR a.designation IS NOT NULL OR a.quantite IS NOT NULL)) THEN
     DELETE FROM public.articles WHERE id=p_id;
   ELSE
     UPDATE public.articles SET reference=NULL,designation=NULL,quantite=NULL,designation_recherche=NULL,nouveau=1 WHERE id=p_id;
   END IF;
   RETURN 1;
 END IF;
 IF p_action NOT IN ('create','update') OR p_article IS NULL THEN RAISE EXCEPTION 'Action invalide'; END IF;
 v_marque:=nullif(btrim(p_article->>'marque'),''); v_reference:=nullif(btrim(p_article->>'reference'),'');
 v_casier:=nullif(upper(btrim(p_article->>'casier')),''); v_designation:=nullif(btrim(p_article->>'designation'),''); v_quantite:=nullif(btrim(p_article->>'quantite'),'');
 v_norm:=CASE WHEN v_designation IS NULL THEN NULL ELSE p_article->>'designation_recherche' END;
 IF v_marque IS NULL THEN RAISE EXCEPTION 'Marque obligatoire'; END IF;
 IF v_casier IS NULL AND v_reference IS NULL THEN RAISE EXCEPTION 'Reference obligatoire pour un article en attente'; END IF;
 IF v_quantite ~ '^-[0-9]+([.,][0-9]+)?$' AND replace(v_quantite,',','.')::numeric<0 THEN RAISE EXCEPTION 'Quantite negative'; END IF;
 parts:=regexp_match(v_casier,'^([0-9]{3})([A-Z]+)([0-9]+)$');
 SELECT coalesce(array_agg(id ORDER BY id),ARRAY[]::bigint[]) INTO group_ids FROM public.articles WHERE v_casier IS NOT NULL AND upper(btrim(casier))=v_casier;
 IF p_action='create' OR upper(btrim(oldrow.casier)) IS DISTINCT FROM v_casier THEN
   IF group_ids IS DISTINCT FROM coalesce(p_group,ARRAY[]::bigint[]) THEN RAISE EXCEPTION 'Le contenu du casier a change. Actualisez et recommencez.' USING ERRCODE='40001'; END IF;
   IF v_casier IS NOT NULL AND parts IS NULL AND cardinality(group_ids)=0 THEN RAISE EXCEPTION 'Format de casier invalide'; END IF;
   IF cardinality(group_ids)>0 AND v_reference IS NULL AND v_designation IS NULL AND v_quantite IS NULL THEN RAISE EXCEPTION 'Ce casier existe deja'; END IF;
 END IF;
 IF p_action='create' THEN
   IF cardinality(group_ids)>0 AND v_reference IS NULL AND EXISTS (SELECT 1 FROM public.articles WHERE id=ANY(group_ids) AND (reference IS NOT NULL OR designation IS NOT NULL OR quantite IS NOT NULL)) THEN RAISE EXCEPTION 'Reference obligatoire pour un casier occupe'; END IF;
   SELECT min(id) INTO reusable FROM public.articles WHERE id=ANY(group_ids) AND reference IS NULL AND designation IS NULL AND quantite IS NULL;
   IF reusable IS NULL THEN
     INSERT INTO public.articles(marque,reference,casier,designation,quantite,nouveau,etagere,hauteur,position,designation_recherche) VALUES(v_marque,v_reference,v_casier,v_designation,v_quantite,1,parts[1],parts[2],parts[3],v_norm);
     RETURN 1;
   END IF;
   p_id:=reusable;
 END IF;
 UPDATE public.articles SET marque=v_marque,reference=v_reference,casier=v_casier,designation=v_designation,quantite=v_quantite,nouveau=1,etagere=parts[1],hauteur=parts[2],position=parts[3],designation_recherche=v_norm WHERE id=p_id;
 RETURN 1;
END; $$;
REVOKE ALL ON FUNCTION public.stock_v12_snapshot() FROM PUBLIC,anon,authenticated;
REVOKE ALL ON FUNCTION public.stock_v12_mutation(text,bigint,timestamptz,jsonb,bigint[]) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.stock_v12_snapshot() TO authenticated;
GRANT EXECUTE ON FUNCTION public.stock_v12_mutation(text,bigint,timestamptz,jsonb,bigint[]) TO authenticated;
-- Les clients ecrivent exclusivement via la fonction securisee; les lectures RLS restent actives.
REVOKE DELETE ON public.articles FROM authenticated;
REVOKE INSERT (marque,reference,casier,designation,quantite,nouveau,etagere,hauteur,position,designation_recherche), UPDATE (marque,reference,casier,designation,quantite,nouveau,etagere,hauteur,position,designation_recherche) ON public.articles FROM authenticated;
REVOKE INSERT,UPDATE ON public.articles FROM authenticated;
REVOKE USAGE ON SEQUENCE public.articles_id_seq, sudalpes_private.web_ligne_seq FROM authenticated;
COMMIT;
NOTIFY pgrst, 'reload schema';
