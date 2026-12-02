-- Migración segura: agrega columnas sin borrar datos existentes.
-- Ejecutar en Supabase → SQL Editor.

-- Teléfono opcional
ALTER TABLE public.boletos
  ADD COLUMN IF NOT EXISTS telefono text;

-- Estatus del boleto
ALTER TABLE public.boletos
  ADD COLUMN IF NOT EXISTS estatus text;

-- Rellenar estatus a partir de vendido actual (no borra nada)
UPDATE public.boletos
SET estatus = CASE
  WHEN vendido = true THEN 'vendido'
  ELSE 'libre'
END
WHERE estatus IS NULL;

-- Default + NOT NULL + check
ALTER TABLE public.boletos
  ALTER COLUMN estatus SET DEFAULT 'libre';

ALTER TABLE public.boletos
  ALTER COLUMN estatus SET NOT NULL;

ALTER TABLE public.boletos
  DROP CONSTRAINT IF EXISTS boletos_estatus_check;

ALTER TABLE public.boletos
  ADD CONSTRAINT boletos_estatus_check
  CHECK (estatus IN ('vendido', 'pagado', 'libre', 'apartado'));
