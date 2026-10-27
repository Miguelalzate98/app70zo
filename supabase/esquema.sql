-- 70zo: esquema para Supabase (Módulo 10: Sincronización).
-- Pega todo este archivo en Supabase > SQL Editor > New query y dale Run.
-- Se puede ejecutar varias veces sin dañar nada.
--
-- Cada tabla es un espejo de la base de datos del celular. La columna
-- servidor_en la pone el servidor en cada cambio y sirve para que cada
-- celular baje solo lo nuevo.

create or replace function public.tocar_servidor_en()
returns trigger
language plpgsql
as $$
begin
  new.servidor_en := clock_timestamp();
  return new;
end;
$$;

-- Configuraciones
create table if not exists public.configuraciones (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  nombre_discoteca text,
  hora_corte_jornada bigint,
  moneda text,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists configuraciones_servidor_en on public.configuraciones (servidor_en);
drop trigger if exists configuraciones_tocar on public.configuraciones;
create trigger configuraciones_tocar before insert or update on public.configuraciones
  for each row execute function public.tocar_servidor_en();
alter table public.configuraciones enable row level security;
drop policy if exists "cuenta de la discoteca" on public.configuraciones;
create policy "cuenta de la discoteca" on public.configuraciones
  for all to authenticated using (true) with check (true);

-- MetodosPago
create table if not exists public.metodos_pago (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  nombre text,
  activo smallint,
  orden bigint,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists metodos_pago_servidor_en on public.metodos_pago (servidor_en);
drop trigger if exists metodos_pago_tocar on public.metodos_pago;
create trigger metodos_pago_tocar before insert or update on public.metodos_pago
  for each row execute function public.tocar_servidor_en();
alter table public.metodos_pago enable row level security;
drop policy if exists "cuenta de la discoteca" on public.metodos_pago;
create policy "cuenta de la discoteca" on public.metodos_pago
  for all to authenticated using (true) with check (true);

-- Usuarios
create table if not exists public.usuarios (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  nombre text,
  rol text,
  pin_hash text,
  pin_sal text,
  activo smallint,
  ultimo_ingreso text,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists usuarios_servidor_en on public.usuarios (servidor_en);
drop trigger if exists usuarios_tocar on public.usuarios;
create trigger usuarios_tocar before insert or update on public.usuarios
  for each row execute function public.tocar_servidor_en();
alter table public.usuarios enable row level security;
drop policy if exists "cuenta de la discoteca" on public.usuarios;
create policy "cuenta de la discoteca" on public.usuarios
  for all to authenticated using (true) with check (true);

-- Categorias
create table if not exists public.categorias (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  nombre text,
  orden bigint,
  activo smallint,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists categorias_servidor_en on public.categorias (servidor_en);
drop trigger if exists categorias_tocar on public.categorias;
create trigger categorias_tocar before insert or update on public.categorias
  for each row execute function public.tocar_servidor_en();
alter table public.categorias enable row level security;
drop policy if exists "cuenta de la discoteca" on public.categorias;
create policy "cuenta de la discoteca" on public.categorias
  for all to authenticated using (true) with check (true);

-- Productos
create table if not exists public.productos (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  nombre text,
  categoria_id text,
  presentacion text,
  unidades_por_caja bigint,
  costo_unitario bigint,
  precio_venta bigint,
  stock_minimo bigint,
  activo smallint,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists productos_servidor_en on public.productos (servidor_en);
drop trigger if exists productos_tocar on public.productos;
create trigger productos_tocar before insert or update on public.productos
  for each row execute function public.tocar_servidor_en();
alter table public.productos enable row level security;
drop policy if exists "cuenta de la discoteca" on public.productos;
create policy "cuenta de la discoteca" on public.productos
  for all to authenticated using (true) with check (true);

-- Proveedores
create table if not exists public.proveedores (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  nombre text,
  telefono text,
  nit text,
  notas text,
  activo smallint,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists proveedores_servidor_en on public.proveedores (servidor_en);
drop trigger if exists proveedores_tocar on public.proveedores;
create trigger proveedores_tocar before insert or update on public.proveedores
  for each row execute function public.tocar_servidor_en();
alter table public.proveedores enable row level security;
drop policy if exists "cuenta de la discoteca" on public.proveedores;
create policy "cuenta de la discoteca" on public.proveedores
  for all to authenticated using (true) with check (true);

-- Compras
create table if not exists public.compras (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  tipo text,
  proveedor_id text,
  fecha text,
  jornada text,
  numero_factura text,
  total bigint,
  usuario_id text,
  nota text,
  anulada smallint,
  motivo_anulacion text,
  anulada_por text,
  anulada_en text,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists compras_servidor_en on public.compras (servidor_en);
drop trigger if exists compras_tocar on public.compras;
create trigger compras_tocar before insert or update on public.compras
  for each row execute function public.tocar_servidor_en();
alter table public.compras enable row level security;
drop policy if exists "cuenta de la discoteca" on public.compras;
create policy "cuenta de la discoteca" on public.compras
  for all to authenticated using (true) with check (true);

-- LineasCompra
create table if not exists public.lineas_compra (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  compra_id text,
  producto_id text,
  cajas bigint,
  sueltas bigint,
  unidades bigint,
  costo_unitario bigint,
  subtotal bigint,
  costo_anterior bigint,
  costo_resultante bigint,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists lineas_compra_servidor_en on public.lineas_compra (servidor_en);
drop trigger if exists lineas_compra_tocar on public.lineas_compra;
create trigger lineas_compra_tocar before insert or update on public.lineas_compra
  for each row execute function public.tocar_servidor_en();
alter table public.lineas_compra enable row level security;
drop policy if exists "cuenta de la discoteca" on public.lineas_compra;
create policy "cuenta de la discoteca" on public.lineas_compra
  for all to authenticated using (true) with check (true);

-- Salidas
create table if not exists public.salidas (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  tipo text,
  motivo text,
  responsable text,
  fecha text,
  jornada text,
  usuario_id text,
  unidades bigint,
  valor_costo bigint,
  valor_venta bigint,
  anulada smallint,
  motivo_anulacion text,
  anulada_por text,
  anulada_en text,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists salidas_servidor_en on public.salidas (servidor_en);
drop trigger if exists salidas_tocar on public.salidas;
create trigger salidas_tocar before insert or update on public.salidas
  for each row execute function public.tocar_servidor_en();
alter table public.salidas enable row level security;
drop policy if exists "cuenta de la discoteca" on public.salidas;
create policy "cuenta de la discoteca" on public.salidas
  for all to authenticated using (true) with check (true);

-- Cierres
create table if not exists public.cierres (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  jornada text,
  fecha text,
  usuario_id text,
  unidades_vendidas bigint,
  ventas_esperadas bigint,
  costo_vendido bigint,
  recaudado bigint,
  diferencia bigint,
  nota text,
  anulado smallint,
  motivo_anulacion text,
  anulado_por text,
  anulado_en text,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists cierres_servidor_en on public.cierres (servidor_en);
drop trigger if exists cierres_tocar on public.cierres;
create trigger cierres_tocar before insert or update on public.cierres
  for each row execute function public.tocar_servidor_en();
alter table public.cierres enable row level security;
drop policy if exists "cuenta de la discoteca" on public.cierres;
create policy "cuenta de la discoteca" on public.cierres
  for all to authenticated using (true) with check (true);

-- LineasCierre
create table if not exists public.lineas_cierre (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  cierre_id text,
  producto_id text,
  stock_inicial bigint,
  entradas bigint,
  salidas bigint,
  ajustes bigint,
  stock_sistema bigint,
  contado bigint,
  vendido bigint,
  sobrante bigint,
  precio_venta bigint,
  costo_unitario bigint,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists lineas_cierre_servidor_en on public.lineas_cierre (servidor_en);
drop trigger if exists lineas_cierre_tocar on public.lineas_cierre;
create trigger lineas_cierre_tocar before insert or update on public.lineas_cierre
  for each row execute function public.tocar_servidor_en();
alter table public.lineas_cierre enable row level security;
drop policy if exists "cuenta de la discoteca" on public.lineas_cierre;
create policy "cuenta de la discoteca" on public.lineas_cierre
  for all to authenticated using (true) with check (true);

-- RecaudosCierre
create table if not exists public.recaudos_cierre (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  cierre_id text,
  metodo_pago_id text,
  nombre_metodo text,
  valor bigint,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists recaudos_cierre_servidor_en on public.recaudos_cierre (servidor_en);
drop trigger if exists recaudos_cierre_tocar on public.recaudos_cierre;
create trigger recaudos_cierre_tocar before insert or update on public.recaudos_cierre
  for each row execute function public.tocar_servidor_en();
alter table public.recaudos_cierre enable row level security;
drop policy if exists "cuenta de la discoteca" on public.recaudos_cierre;
create policy "cuenta de la discoteca" on public.recaudos_cierre
  for all to authenticated using (true) with check (true);

-- Movimientos
create table if not exists public.movimientos (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  producto_id text,
  tipo text,
  cantidad bigint,
  fecha text,
  jornada text,
  usuario_id text,
  costo_unitario bigint,
  nota text,
  referencia_id text,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists movimientos_servidor_en on public.movimientos (servidor_en);
drop trigger if exists movimientos_tocar on public.movimientos;
create trigger movimientos_tocar before insert or update on public.movimientos
  for each row execute function public.tocar_servidor_en();
alter table public.movimientos enable row level security;
drop policy if exists "cuenta de la discoteca" on public.movimientos;
create policy "cuenta de la discoteca" on public.movimientos
  for all to authenticated using (true) with check (true);

-- RegistrosBitacora
create table if not exists public.registros_bitacora (
  id text primary key,
  creado_en text,
  actualizado_en text,
  eliminado_en text,
  fecha text,
  usuario_id text,
  entidad text,
  entidad_id text,
  accion text,
  descripcion text,
  detalle text,
  servidor_en timestamptz not null default clock_timestamp()
);
create index if not exists registros_bitacora_servidor_en on public.registros_bitacora (servidor_en);
drop trigger if exists registros_bitacora_tocar on public.registros_bitacora;
create trigger registros_bitacora_tocar before insert or update on public.registros_bitacora
  for each row execute function public.tocar_servidor_en();
alter table public.registros_bitacora enable row level security;
drop policy if exists "cuenta de la discoteca" on public.registros_bitacora;
create policy "cuenta de la discoteca" on public.registros_bitacora
  for all to authenticated using (true) with check (true);
