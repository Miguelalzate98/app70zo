import 'package:drift/drift.dart' show Value, Variable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/database/ids.dart';
import '../../core/providers.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/avisos.dart';
import '../../core/widgets/campos.dart';

/// Metas de venta en pesos. 0 = sin meta.
typedef Metas = ({int noche, int mes});

/// Las metas guardadas. Las columnas `meta_noche` y `meta_mes` se manejan
/// con SQL directo (ver AppDatabase._asegurarCodigoBarras), por eso no
/// están en el modelo Configuracion. Viajan al Drive con lo demás.
final metasProvider = StreamProvider<Metas>((ref) async* {
  final db = ref.watch(baseDatosProvider);
  await _asegurarColumnas(db);
  yield* db
      .customSelect(
        'SELECT meta_noche, meta_mes FROM configuraciones WHERE id = ?',
        variables: [Variable.withString(idConfiguracion)],
        readsFrom: {db.configuraciones},
      )
      .watch()
      .map((filas) {
        if (filas.isEmpty) return (noche: 0, mes: 0);
        final fila = filas.first;
        return (
          noche: fila.readNullable<int>('meta_noche') ?? 0,
          mes: fila.readNullable<int>('meta_mes') ?? 0,
        );
      });
});

/// Crea las columnas si faltan. Normalmente ya las creó la base al abrir,
/// pero en la web la base puede venir abierta desde otra pestaña con la
/// versión anterior de la app.
Future<void> _asegurarColumnas(AppDatabase db) async {
  final columnas =
      await db.customSelect('PRAGMA table_info(configuraciones)').get();
  if (columnas.isEmpty) return;
  for (final meta in ['meta_noche', 'meta_mes']) {
    if (!columnas.any((c) => c.data['name'] == meta)) {
      await db.customStatement(
        'ALTER TABLE configuraciones ADD COLUMN $meta INTEGER',
      );
    }
  }
}

/// Guarda las metas y las marca para subir al Drive.
Future<void> guardarMetas(
  AppDatabase db, {
  required int noche,
  required int mes,
}) async {
  if (noche < 0 || mes < 0) return;
  await _asegurarColumnas(db);
  await db.transaction(() async {
    await db.customUpdate(
      'UPDATE configuraciones SET meta_noche = ?, meta_mes = ? WHERE id = ?',
      variables: [
        Variable.withInt(noche),
        Variable.withInt(mes),
        Variable.withString(idConfiguracion),
      ],
      updates: {db.configuraciones},
    );
    await (db.update(db.configuraciones)
          ..where((t) => t.id.equals(idConfiguracion)))
        .write(
      ConfiguracionesCompanion(
        actualizadoEn: Value(DateTime.now()),
        pendienteSync: const Value(true),
      ),
    );
  });
}

/// Cuánto se lleva de una meta: 0.0 a 1.0 (o más si se pasó).
double avanceMeta(int vendido, int meta) => meta <= 0 ? 0 : vendido / meta;

/// Los dos campos de las metas y el botón para guardarlas (en Ajustes).
class CamposMetas extends ConsumerStatefulWidget {
  const CamposMetas({super.key});

  @override
  ConsumerState<CamposMetas> createState() => _CamposMetasState();
}

class _CamposMetasState extends ConsumerState<CamposMetas> {
  final _noche = TextEditingController();
  final _mes = TextEditingController();
  Metas? _guardadas;
  bool _guardando = false;

  @override
  void dispose() {
    _noche.dispose();
    _mes.dispose();
    super.dispose();
  }

  void _llenar(Metas metas) {
    _guardadas = metas;
    _noche.text = metas.noche > 0 ? separarMiles(metas.noche) : '';
    _mes.text = metas.mes > 0 ? separarMiles(metas.mes) : '';
  }

  bool get _cambio {
    final guardadas = _guardadas;
    if (guardadas == null) return false;
    return (leerEntero(_noche.text) ?? 0) != guardadas.noche ||
        (leerEntero(_mes.text) ?? 0) != guardadas.mes;
  }

  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();
    setState(() => _guardando = true);
    await ejecutarConAviso(
      context,
      () => guardarMetas(
        ref.read(baseDatosProvider),
        noche: leerEntero(_noche.text) ?? 0,
        mes: leerEntero(_mes.text) ?? 0,
      ),
      mensajeExito: 'Metas guardadas',
    );
    if (mounted) setState(() => _guardando = false);
  }

  @override
  Widget build(BuildContext context) {
    final metas = ref.watch(metasProvider);
    final valor = metas.value;
    if (valor == null && metas.hasError) {
      return Text(
        'No se pudieron cargar las metas. Cierra y vuelve a abrir la app.',
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    }
    if (valor == null) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    // La primera vez, o si llegaron metas nuevas desde otro equipo y aquí
    // no se está editando nada.
    if (_guardadas == null || (_guardadas != valor && !_cambio)) {
      _llenar(valor);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Campo(
          controlador: _noche,
          etiqueta: 'Meta por noche',
          ayuda: 'Lo que esperas vender en una noche',
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 12),
        _Campo(
          controlador: _mes,
          etiqueta: 'Meta del mes',
          ayuda: 'Lo que esperas vender en todo el mes',
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _cambio && !_guardando ? _guardar : null,
          icon: const Icon(Icons.flag_rounded),
          label: const Text('Guardar metas'),
        ),
      ],
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({
    required this.controlador,
    required this.etiqueta,
    required this.ayuda,
    required this.onChanged,
  });

  final TextEditingController controlador;
  final String etiqueta;
  final String ayuda;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controlador,
      decoration: InputDecoration(
        labelText: etiqueta,
        prefixText: r'$ ',
        helperText: ayuda,
        hintText: 'Sin meta',
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FormateadorMiles()],
      onChanged: (_) => onChanged(),
    );
  }
}
