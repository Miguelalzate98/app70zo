import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import 'servicio_sincronizacion.dart';
import 'sincronizacion_providers.dart';

/// Vincular este celular con Supabase y ver el estado. Solo administrador.
class PantallaSincronizacion extends ConsumerWidget {
  const PantallaSincronizacion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(sincronizacionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Sincronización')),
      body: estado.vinculado
          ? _Estado(estado: estado)
          : const _FormularioVinculo(),
    );
  }
}

class _Estado extends ConsumerWidget {
  const _Estado({required this.estado});

  final EstadoSincronizacion estado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final notificador = ref.read(sincronizacionProvider.notifier);
    final hayError = estado.error != null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: Icon(
              hayError ? Icons.cloud_off : Icons.cloud_done_outlined,
              color: hayError ? tema.colorScheme.error : const Color(0xFF4ADE80),
              size: 32,
            ),
            title: Text(hayError ? 'Con problemas' : 'Vinculado'),
            subtitle: Text(
              [
                if (estado.correo != null) estado.correo!,
                estado.ultima == null
                    ? 'Aún sin sincronizar'
                    : 'Última vez: ${formatoFechaHora(estado.ultima!)}',
              ].join('\n'),
            ),
          ),
        ),
        if (hayError)
          Card(
            color: tema.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                estado.error!,
                style: TextStyle(color: tema.colorScheme.onErrorContainer),
              ),
            ),
          ),
        ListTile(
          leading: const Icon(Icons.pending_outlined),
          title: const Text('Cambios por subir'),
          trailing: Text(
            '${estado.pendientes}',
            style: tema.textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: estado.enCurso ? null : notificador.sincronizar,
          icon: estado.enCurso
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.sync),
          label: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(estado.enCurso ? 'Sincronizando...' : 'Sincronizar ahora'),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'La app se sincroniza sola cada 2 minutos mientras está abierta y '
          'cada vez que vuelves a ella. Sin internet sigue funcionando: los '
          'cambios se suben cuando vuelve la conexión.\n\n'
          'Recomendación: haz el cierre de cada noche en un solo celular.',
          style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: estado.enCurso
              ? null
              : () async {
                  final confirmar = await showDialog<bool>(
                    context: context,
                    builder: (contexto) => AlertDialog(
                      title: const Text('¿Desvincular este celular?'),
                      content: const Text(
                        'Dejará de sincronizarse. Los datos que tiene se '
                        'conservan. Si vuelves a vincularlo, se reemplazarán '
                        'por los de la nube.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(contexto).pop(false),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(contexto).pop(true),
                          child: const Text('Desvincular'),
                        ),
                      ],
                    ),
                  );
                  if (confirmar == true) await notificador.desvincular();
                },
          icon: const Icon(Icons.link_off),
          label: const Text('Desvincular este celular'),
        ),
      ],
    );
  }
}

class _FormularioVinculo extends ConsumerStatefulWidget {
  const _FormularioVinculo();

  @override
  ConsumerState<_FormularioVinculo> createState() => _FormularioVinculoState();
}

class _FormularioVinculoState extends ConsumerState<_FormularioVinculo> {
  final _formulario = GlobalKey<FormState>();
  final _url = TextEditingController();
  final _clave = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  bool _ocultar = true;
  bool _trabajando = false;

  @override
  void dispose() {
    for (final c in [_url, _clave, _correo, _contrasena]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _vincular({bool reemplazar = false}) async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _trabajando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final resultado =
          await ref.read(sincronizacionProvider.notifier).vincular(
                url: _url.text,
                claveAnonima: _clave.text,
                correo: _correo.text,
                clave: _contrasena.text,
                reemplazarLocal: reemplazar,
              );
      mensajero.showSnackBar(
        SnackBar(
          content: Text(
            reemplazar
                ? 'Vinculado. Se bajaron ${resultado.bajadas} registros de la nube.'
                : 'Vinculado. Se subieron ${resultado.subidas} registros a la nube.',
          ),
        ),
      );
    } on ConfirmacionRequerida {
      if (!mounted) return;
      setState(() => _trabajando = false);
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (contexto) => AlertDialog(
          title: const Text('La nube ya tiene datos'),
          content: const Text(
            'Otro celular ya está sincronizando con esta cuenta. Al vincular '
            'este, se BORRARÁN los datos que tiene este celular y se '
            'reemplazarán por los de la nube (usuarios, productos, '
            'inventario y cierres).\n\nDespués tendrás que entrar con un PIN '
            'de los usuarios de la nube.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(contexto).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(contexto).pop(true),
              child: const Text('Reemplazar y vincular'),
            ),
          ],
        ),
      );
      if (confirmar == true) await _vincular(reemplazar: true);
      return;
    } on ErrorValidacion catch (error) {
      mensajero.showSnackBar(SnackBar(content: Text(error.mensaje)));
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo vincular: $error')),
      );
    }
    if (mounted) setState(() => _trabajando = false);
  }

  String? _requerido(String? v) =>
      (v ?? '').trim().isEmpty ? 'Este campo es obligatorio.' : null;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Form(
      key: _formulario,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Vincula este celular con la cuenta de la discoteca en Supabase '
            'para tener los mismos datos en todos los celulares.',
            style: tema.textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Los datos los sacas de Supabase: la dirección y la clave en '
            'Project Settings > API, y el correo y la contraseña del usuario '
            'que creaste en Authentication > Users. La guía completa está en '
            'el archivo SINCRONIZACION.md.',
            style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _url,
            decoration: const InputDecoration(
              labelText: 'Project URL',
              hintText: 'https://xxxxxxxx.supabase.co',
            ),
            keyboardType: TextInputType.url,
            autocorrect: false,
            validator: _requerido,
          ),
          TextFormField(
            controller: _clave,
            decoration: const InputDecoration(
              labelText: 'Clave anon public',
              hintText: 'eyJhbGciOi...',
            ),
            autocorrect: false,
            maxLines: 2,
            validator: _requerido,
          ),
          TextFormField(
            controller: _correo,
            decoration: const InputDecoration(labelText: 'Correo de la cuenta'),
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            validator: _requerido,
          ),
          TextFormField(
            controller: _contrasena,
            decoration: InputDecoration(
              labelText: 'Contraseña',
              suffixIcon: IconButton(
                icon: Icon(_ocultar ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _ocultar = !_ocultar),
              ),
            ),
            obscureText: _ocultar,
            autocorrect: false,
            validator: _requerido,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _trabajando ? null : () => _vincular(),
            icon: _trabajando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.link),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Vincular este celular'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'El primer celular que se vincula sube sus datos a la nube. Los '
            'siguientes toman los datos de la nube.',
            style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

