import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/avisos.dart';
import '../../core/widgets/dialogos.dart';
import '../../core/widgets/adaptable.dart';
import '../../core/theme/tema.dart';
import '../acceso/acceso_providers.dart';
import '../ajustes/ajustes_providers.dart';
import '../inventario/inventario_providers.dart';
import 'calculos_cierre.dart';
import 'cierre_providers.dart';
import 'cierres_repository.dart';
import 'compartir_cierre.dart';
import 'widgets_cierre.dart';

Color get _verde => Colores70zo.verde;

class PantallaDetalleCierre extends ConsumerWidget {
  const PantallaDetalleCierre({
    super.key,
    required this.cierreId,
    this.recien = false,
  });

  final String cierreId;

  /// Se acaba de cerrar la noche: se resalta el envío del resumen.
  final bool recien;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detalle = ref.watch(detalleCierreProvider(cierreId));
    final esAdmin = ref.watch(esAdminProvider);
    final listaCategorias = ref.watch(categoriasProvider).value;
    final categorias = <String, String>{
      if (listaCategorias != null)
        for (final c in listaCategorias) c.id: c.nombre,
    };

    return detalle.when(
      loading: () =>
      const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('No se pudo cargar: $error')),
      ),
      data: (d) => d == null
          ? Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Este cierre no existe.')),
      )
          : _Contenido(
              detalle: d,
              esAdmin: esAdmin,
              categorias: categorias,
              recien: recien,
            ),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({
    required this.detalle,
    required this.esAdmin,
    required this.categorias,
    required this.recien,
  });

  final bool recien;

  final DetalleCierre detalle;
  final bool esAdmin;
  final Map<String, String> categorias;

  Future<void> _corregir(BuildContext context, WidgetRef ref) async {
    final motivo = await pedirTexto(
      context,
      titulo: 'Corregir cierre',
      etiqueta: 'Motivo (luego podrás cerrar la noche de nuevo)',
      largoMaximo: 150,
    );
    if (motivo == null || !context.mounted) return;
    await ejecutarConAviso(
      context,
          () => ref.read(cierresRepositoryProvider).anular(detalle.cierre, motivo),
      mensajeExito: 'Cierre anulado. Ya puedes cerrar la noche de nuevo.',
    );
  }

  Future<void> _compartir(
      BuildContext context,
      WidgetRef ref,
      String formato,
      ) async {
    final discoteca =
        ref.read(configuracionProvider).value?.nombreDiscoteca ?? '70zo';
    final mensajero = ScaffoldMessenger.of(context);
    try {
      if (formato == 'whatsapp') {
        final abrio = await enviarCierreWhatsApp(
          detalle,
          discoteca: discoteca,
          categorias: categorias,
        );
        if (!abrio) {
          await compartirTexto(
            detalle,
            discoteca: discoteca,
            categorias: categorias,
          );
        }
      } else if (formato == 'pdf') {
        await compartirPdf(
          detalle,
          discoteca: discoteca,
          categorias: categorias,
        );
      } else {
        await compartirTexto(
          detalle,
          discoteca: discoteca,
          categorias: categorias,
        );
      }
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo compartir: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final cierre = detalle.cierre;
    final grupos = vendidoPorCategoria(detalle, categorias);
    final sinVenta = detalle.lineas
        .where((l) => l.linea.vendido == 0 && l.linea.sobrante == 0)
        .toList()
      ..sort((a, b) => a.producto.nombre.compareTo(b.producto.nombre));
    final sobrantes =
    detalle.lineas.where((l) => l.linea.sobrante > 0).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(formatoFechaCorta(cierre.jornada)),
        actions: [
          IconButton(
            tooltip: 'Compartir por WhatsApp',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _compartir(context, ref, 'texto'),
          ),
          if (esAdmin)
            PopupMenuButton<String>(
              onSelected: (opcion) => opcion == 'corregir'
                  ? _corregir(context, ref)
                  : _compartir(context, ref, opcion),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'pdf',
                  child: ListTile(
                    leading: Icon(Icons.picture_as_pdf_outlined),
                    title: Text('Compartir PDF'),
                  ),
                ),
                if (!cierre.anulado)
                  const PopupMenuItem(
                    value: 'corregir',
                    child: ListTile(
                      leading: Icon(Icons.edit_note),
                      title: Text('Corregir cierre'),
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: ListaPorSecciones(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        secciones: [
          Seccion.ancha([
            _Encabezado(detalle: detalle, esAdmin: esAdmin),
            if (!cierre.anulado) ...[
              const SizedBox(height: 12),
              _EnviarResumen(
                recien: recien,
                onWhatsApp: () => _compartir(context, ref, 'whatsapp'),
                onPdf: () => _compartir(context, ref, 'pdf'),
                onOtro: () => _compartir(context, ref, 'texto'),
              ),
            ],
            if (cierre.anulado) ...[
              const SizedBox(height: 12),
              Card(
                color: tema.colorScheme.errorContainer,
                child: ListTile(
                  leading: Icon(
                    Icons.block,
                    color: tema.colorScheme.onErrorContainer,
                  ),
                  title: Text(
                    'Cierre anulado',
                    style: TextStyle(color: tema.colorScheme.onErrorContainer),
                  ),
                  subtitle: Text(
                    [
                      cierre.motivoAnulacion ?? '',
                      if (detalle.anuladoPor != null) detalle.anuladoPor!,
                      if (cierre.anuladoEn != null)
                        formatoFechaHora(cierre.anuladoEn!),
                    ].where((t) => t.isNotEmpty).join(' · '),
                    style: TextStyle(color: tema.colorScheme.onErrorContainer),
                  ),
                ),
              ),
            ],
            if (cierre.nota != null) ...[
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.notes),
                  title: Text(cierre.nota!),
                ),
              ),
            ],
          ]),
          Seccion([
            const SizedBox(height: 24),
            Text(
              'Lo que se vendió',
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            if (grupos.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Esta noche no se anotaron ventas.'),
              ),
            for (final grupo in grupos) _TarjetaGrupo(grupo: grupo),
            if (grupos.isNotEmpty)
              _BarraTotal(
                unidades: cierre.unidadesVendidas,
                venta: cierre.ventasEsperadas,
              ),
          ]),
          Seccion([
            if (sobrantes.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Hubo más de lo esperado',
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              for (final l in sobrantes)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.add_circle_outline,
                    color: colorCaja(context, EstadoCaja.sobrante),
                  ),
                  title: Text(nombreProductoCierre(l)),
                  trailing: Text(
                    '+${l.linea.sobrante}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
            ],
            if (sinVenta.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: ExpansionTile(
                  shape: const Border(),
                  leading: const Icon(Icons.remove_circle_outline),
                  title: Text('Sin venta (${sinVenta.length})'),
                  subtitle: const Text('Artículos que no se vendieron'),
                  children: [
                    for (final l in sinVenta)
                      ListTile(
                        dense: true,
                        title: Text(nombreProductoCierre(l)),
                        trailing: Text(
                          'quedan ${l.linea.contado}',
                          style: TextStyle(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ]),
        ],
      ),
    );
  }
}

/// Mandar el resumen de la noche: WhatsApp (el botón grande), PDF u otra
/// app. Recién cerrada la noche se resalta con un saludo.
class _EnviarResumen extends StatelessWidget {
  const _EnviarResumen({
    required this.recien,
    required this.onWhatsApp,
    required this.onPdf,
    required this.onOtro,
  });

  final bool recien;
  final VoidCallback onWhatsApp;
  final VoidCallback onPdf;
  final VoidCallback onOtro;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    const verdeWhatsApp = Color(0xFF25D366);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: verdeWhatsApp.withValues(alpha: recien ? 0.14 : 0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: verdeWhatsApp.withValues(alpha: recien ? 0.6 : 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                recien ? Icons.celebration_rounded : Icons.forum_outlined,
                color: verdeWhatsApp,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recien ? '¡Noche cerrada!' : 'Resumen de la noche',
                      style: tema.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Venta, cuadre de caja y lo más vendido, listo para '
                      'mandar.',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: verdeWhatsApp,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: onWhatsApp,
            icon: const Icon(Icons.send_rounded),
            label: const Text('Enviar por WhatsApp'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('PDF'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onOtro,
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Otra app'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.detalle, required this.esAdmin});

  final DetalleCierre detalle;
  final bool esAdmin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cierre = detalle.cierre;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _verde.withValues(alpha: 0.30),
            _verde.withValues(alpha: 0.06),
          ],
        ),
        border: Border.all(color: _verde.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            nombreJornada(cierre.jornada),
            style: tema.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            'Cerró ${detalle.usuario ?? 'sin usuario'} · '
                '${formatoFechaHora(cierre.fecha)}',
            style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Text(
            'Total de venta',
            style: tema.textTheme.labelLarge?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatoPesos(cierre.ventasEsperadas),
              style: tema.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: _verde,
                decoration: cierre.anulado ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Pildora(
                icono: Icons.local_bar_outlined,
                texto: '${cierre.unidadesVendidas} vendidas',
              ),
              if (esAdmin)
                _Pildora(
                  icono: Icons.trending_up,
                  texto: 'Ganancia ${formatoPesos(detalle.gananciaBruta)}',
                ),
            ],
          ),
          if (cierre.recaudado > 0) ...[
            const SizedBox(height: 12),
            const Divider(),
            FilaValor('Dinero recibido', formatoPesos(cierre.recaudado)),
            for (final r in detalle.recaudos)
              FilaValor(
                '   ${r.nombreMetodo}',
                formatoPesos(r.valor),
                color: tema.colorScheme.onSurfaceVariant,
              ),
            FilaValor(
              'Caja',
              textoDiferencia(cierre.diferencia),
              color: colorCaja(context, detalle.estado),
              destacado: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _Pildora extends StatelessWidget {
  const _Pildora({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tema.colorScheme.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16),
          const SizedBox(width: 6),
          Text(texto, style: tema.textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _TarjetaGrupo extends StatelessWidget {
  const _TarjetaGrupo({required this.grupo});

  final GrupoVendido grupo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    grupo.nombre.toUpperCase(),
                    style: tema.textTheme.labelLarge?.copyWith(
                      color: tema.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                Text(
                  '${grupo.unidades} und · ${formatoPesos(grupo.venta)}',
                  style: tema.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          for (final l in grupo.lineas)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Container(
                    constraints: const BoxConstraints(minWidth: 38),
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _verde.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${l.linea.vendido}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _verde,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombreProductoCierre(l),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${formatoPesos(l.linea.precioVenta)} c/u',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatoPesos(l.linea.vendido * l.linea.precioVenta),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _BarraTotal extends StatelessWidget {
  const _BarraTotal({required this.unidades, required this.venta});

  final int unidades;
  final int venta;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _verde,
        borderRadius: BorderRadius.circular(16),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w900,
          fontSize: 16,
        ),
        child: Row(
          children: [
            const Expanded(child: Text('TOTAL')),
            Text('$unidades und'),
            const SizedBox(width: 16),
            Text(formatoPesos(venta)),
          ],
        ),
      ),
    );
  }
}
