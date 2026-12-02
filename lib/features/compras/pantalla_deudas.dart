import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/tema.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/estado_vacio.dart';
import 'compras_providers.dart';
import 'compras_repository.dart';

/// Desde cuántos días una factura sin pagar se considera vieja (naranja).
const diasDeudaVieja = 15;

/// Desde cuántos días una factura sin pagar es urgente (roja).
const diasDeudaUrgente = 30;

/// Días que lleva sin pagarse una factura (desde la fecha de la compra).
int diasSinPagar(CompraResumen r, [DateTime? hoy]) {
  final ahora = hoy ?? DateTime.now();
  final f = r.compra.fecha;
  final dia = DateTime(f.year, f.month, f.day);
  final hoyDia = DateTime(ahora.year, ahora.month, ahora.day);
  final dias = hoyDia.difference(dia).inDays;
  return dias < 0 ? 0 : dias;
}

/// Color según lo vieja que está la deuda.
Color colorAntiguedad(int dias) {
  if (dias >= diasDeudaUrgente) return Colores70zo.rojo;
  if (dias >= diasDeudaVieja) return Colores70zo.naranja;
  return Colores70zo.textoSecundario;
}

/// "Hoy", "Ayer", "Hace 5 días".
String textoAntiguedad(int dias) => switch (dias) {
  0 => 'Hoy',
  1 => 'Ayer',
  _ => 'Hace $dias días',
};

/// Lo que se les debe a los proveedores: factura por factura, con su fecha
/// y cuántos días lleva sin pagarse. Las más viejas van primero.
class PantallaDeudas extends ConsumerWidget {
  const PantallaDeudas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compras = ref.watch(comprasProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Lo que debes')),
      body: compras.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('No se pudo cargar: $error')),
        data: (lista) {
          final porPagar = lista.where((r) => r.debe > 0).toList()
            ..sort((a, b) => a.compra.fecha.compareTo(b.compra.fecha));
          if (porPagar.isEmpty) {
            return const SingleChildScrollView(
              child: EstadoVacio(
                icono: Icons.verified_rounded,
                color: Colores70zo.verde,
                titulo: 'Estás al día',
                texto: 'No le debes nada a ningún proveedor. Cuando una '
                    'compra quede fiada o con abono, aparece aquí.',
              ),
            );
          }

          final total = porPagar.fold<int>(0, (s, r) => s + r.debe);
          final viejas =
              porPagar.where((r) => diasSinPagar(r) >= diasDeudaVieja).length;
          final masVieja = diasSinPagar(porPagar.first);

          // Agrupadas por proveedor; primero el que tiene la deuda más vieja.
          final grupos = <String, List<CompraResumen>>{};
          for (final r in porPagar) {
            grupos.putIfAbsent(r.proveedor, () => []).add(r);
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  _Resumen(
                    total: total,
                    facturas: porPagar.length,
                    viejas: viejas,
                    diasMasVieja: masVieja,
                  ),
                  const SizedBox(height: 8),
                  for (final grupo in grupos.entries)
                    _GrupoProveedor(nombre: grupo.key, facturas: grupo.value),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  const _Resumen({
    required this.total,
    required this.facturas,
    required this.viejas,
    required this.diasMasVieja,
  });

  final int total;
  final int facturas;
  final int viejas;
  final int diasMasVieja;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    const blanco = Colors.white;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radios70zo.grande),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: Colores70zo.deuda,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EN TOTAL DEBES',
            style: tema.textTheme.labelMedium?.copyWith(
              color: blanco.withValues(alpha: 0.85),
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatoPesos(total),
              style: tema.textTheme.displaySmall?.copyWith(
                color: blanco,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Text(
            '$facturas ${facturas == 1 ? 'factura' : 'facturas'} por pagar · '
            'la más vieja es de ${textoAntiguedad(diasMasVieja).toLowerCase()}',
            style: TextStyle(color: blanco.withValues(alpha: 0.9)),
          ),
          if (viejas > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: blanco.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: blanco),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      viejas == 1
                          ? '1 factura lleva más de $diasDeudaVieja días sin '
                              'pagarse'
                          : '$viejas facturas llevan más de $diasDeudaVieja '
                              'días sin pagarse',
                      style: const TextStyle(
                        color: blanco,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GrupoProveedor extends StatelessWidget {
  const _GrupoProveedor({required this.nombre, required this.facturas});

  final String nombre;
  final List<CompraResumen> facturas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final total = facturas.fold<int>(0, (s, r) => s + r.debe);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              children: [
                const Icon(Icons.local_shipping_outlined, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    nombre,
                    style: tema.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  formatoPesos(total),
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colores70zo.naranja,
                  ),
                ),
              ],
            ),
          ),
          for (final r in facturas) _FilaFactura(resumen: r),
        ],
      ),
    );
  }
}

class _FilaFactura extends StatelessWidget {
  const _FilaFactura({required this.resumen});

  final CompraResumen resumen;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final compra = resumen.compra;
    final dias = diasSinPagar(resumen);
    final color = colorAntiguedad(dias);
    final pagado = compra.total == 0 ? 0.0 : resumen.pagado / compra.total;
    final detalle = [
      DateFormat("d 'de' MMMM", 'es').format(compra.fecha),
      if (compra.numeroFactura != null && compra.numeroFactura!.isNotEmpty)
        'Fact. ${compra.numeroFactura}',
      'Total ${formatoPesos(compra.total)}',
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
        side: dias >= diasDeudaVieja
            ? BorderSide(color: color.withValues(alpha: 0.6))
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
        onTap: () => context.go('/inventario/compras/${compra.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.schedule_rounded, size: 14, color: color),
                        const SizedBox(width: 4),
                        Text(
                          textoAntiguedad(dias),
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Debes ${formatoPesos(resumen.debe)}',
                    style: tema.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                detalle,
                style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
              ),
              if (resumen.pagado > 0) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pagado.clamp(0, 1).toDouble(),
                    minHeight: 6,
                    color: Colores70zo.verde,
                    backgroundColor: Colores70zo.borde,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Abonaste ${formatoPesos(resumen.pagado)}',
                  style: tema.textTheme.bodySmall
                      ?.copyWith(color: Colores70zo.verde),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
