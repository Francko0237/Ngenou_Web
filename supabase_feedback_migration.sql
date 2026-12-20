-- ==============================================================================
-- NGENOU WEB - EXTENSION DE app_feedback POUR AVIS PUBLICS & MODÉRATION ADMIN
-- À exécuter dans le SQL Editor de Supabase
-- ==============================================================================

-- 1. Permettre aux visiteurs du site web de laisser un avis sans compte (user_id NULL)
ALTER TABLE public.app_feedback
    ALTER COLUMN user_id DROP NOT NULL;

ALTER TABLE public.app_feedback
    ADD COLUMN IF NOT EXISTS author_name TEXT,
    ADD COLUMN IF NOT EXISTS is_visible BOOLEAN NOT NULL DEFAULT TRUE;

CREATE INDEX IF NOT EXISTS idx_app_feedback_visible
    ON public.app_feedback(is_visible, created_at DESC);

-- 2. Politique d'insertion anonyme depuis le site web
DROP POLICY IF EXISTS "Visiteur web envoie un avis" ON public.app_feedback;
CREATE POLICY "Visiteur web envoie un avis"
    ON public.app_feedback FOR INSERT
    TO anon
    WITH CHECK (
        user_id IS NULL
        AND app_platform = 'web'
        AND rating BETWEEN 1 AND 5
        AND char_length(trim(comment)) BETWEEN 4 AND 1000
    );

-- 3. Politiques de modération pour les administrateurs Ngenou Web (admin_users)
DROP POLICY IF EXISTS "Admin web lit tous les avis" ON public.app_feedback;
CREATE POLICY "Admin web lit tous les avis"
    ON public.app_feedback FOR SELECT
    TO authenticated
    USING (public.is_admin());

DROP POLICY IF EXISTS "Admin web modère les avis" ON public.app_feedback;
CREATE POLICY "Admin web modère les avis"
    ON public.app_feedback FOR UPDATE
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Admin web supprime les avis" ON public.app_feedback;
CREATE POLICY "Admin web supprime les avis"
    ON public.app_feedback FOR DELETE
    TO authenticated
    USING (public.is_admin());

-- 4. RPC publique sécurisée (retourne uniquement les avis visibles sans exposer user_id)
CREATE OR REPLACE FUNCTION public.get_public_reviews()
RETURNS TABLE (
    id UUID,
    display_name TEXT,
    rating INTEGER,
    category TEXT,
    comment TEXT,
    app_platform TEXT,
    created_at TIMESTAMPTZ
)
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
    SELECT
        f.id,
        COALESCE(
            NULLIF(trim(f.author_name), ''),
            NULLIF(trim(p.username), ''),
            'Apprenant Ngenou'
        ) AS display_name,
        f.rating,
        f.category,
        f.comment,
        f.app_platform,
        f.created_at
    FROM public.app_feedback f
    LEFT JOIN public.profiles p ON p.id = f.user_id
    WHERE f.is_visible = TRUE
      AND char_length(trim(f.comment)) >= 3
    ORDER BY f.created_at DESC
    LIMIT 30;
$$;

GRANT EXECUTE ON FUNCTION public.get_public_reviews() TO anon, authenticated;

-- 5. RPC admin sécurisée pour la modération sur Ngenou Web
CREATE OR REPLACE FUNCTION public.get_admin_reviews()
RETURNS TABLE (
    id UUID,
    display_name TEXT,
    rating INTEGER,
    category TEXT,
    comment TEXT,
    app_platform TEXT,
    status TEXT,
    is_visible BOOLEAN,
    created_at TIMESTAMPTZ
)
LANGUAGE plpgsql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
BEGIN
    IF NOT (
        public.is_admin()
        OR EXISTS (
            SELECT 1 FROM public.profiles p
            WHERE p.id = auth.uid() AND p.role = 'admin'
        )
    ) THEN
        RAISE EXCEPTION 'Accès refusé';
    END IF;

    RETURN QUERY
    SELECT
        f.id,
        COALESCE(
            NULLIF(trim(f.author_name), ''),
            NULLIF(trim(p.username), ''),
            'Apprenant Ngenou'
        ) AS display_name,
        f.rating,
        f.category,
        f.comment,
        f.app_platform,
        f.status,
        f.is_visible,
        f.created_at
    FROM public.app_feedback f
    LEFT JOIN public.profiles p ON p.id = f.user_id
    ORDER BY f.created_at DESC
    LIMIT 200;
END;
$$;

GRANT EXECUTE ON FUNCTION public.get_admin_reviews() TO authenticated;
