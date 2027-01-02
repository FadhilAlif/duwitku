-- =============================================================================
-- SEED TAMBAHAN KATEGORI BAWAAN (Opsional & Idempotent): Jajan & Parkir
-- =============================================================================
INSERT INTO public.categories (user_id, name, type, icon_name, is_default)
SELECT NULL, seed.name, seed.type, seed.icon_name, TRUE
FROM (
    VALUES
        ('Jajan', 'expense', 'ice_cream'),
        ('Parkir', 'expense', 'parking')
) AS seed(name, type, icon_name)
WHERE NOT EXISTS (
    SELECT 1
    FROM public.categories c
    WHERE c.is_default = TRUE
      AND c.user_id IS NULL
      AND c.name = seed.name
      AND c.type = seed.type
);
