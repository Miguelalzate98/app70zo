import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/avisos.dart';
import '../../core/widgets/dialogos.dart';
import 'acceso_providers.dart';
import 'dialogos_usuario.dart';
import 'rol.dart';

/// Gestión de usuarios. Solo la ve el administrador.
class PantallaUsuarios extends ConsumerWidget {
  const PantallaUsuarios({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarios = ref.watch(todosUsuariosProvider);
    final actual = ref.watch(sesionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _agregar(context, ref),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Agregar'),
      ),
      body: usuarios.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('No se pudieron cargar los usuarios: $error')),
        data: (lista) => ListView.separated(
          padding: const EdgeInsets.only(bottom: 96),
          itemCount: lista.length,
          separatorBuilder: (context, indice) => const Divider(height: 1),
          itemBuilder: (context, indice) {
            final usuario = lista[indice];
            return _FilaUsuario(
              usuario: usuario,
              esYo: usuario.id == actual?.id,
              onTap: () => _opciones(context, ref, usuario),
            );
          },
        ),
      ),
    );
  }

  Future<void> _agregar(BuildContext context, WidgetRef ref) async {
    final datos = await pedirNuevoUsuario(context);
    if (datos == null || !context.mounted) return;
    await ejecutarConAviso(
      context,
      () => ref
          .read(usuariosRepositoryProvider)
          .crear(nombre: datos.nombre, rol: datos.rol, pin: datos.pin),
      mensajeExito: '${datos.nombre.trim()} fue agregado',
    );
  }

  Future<void> _opciones(
    BuildContext context,
    WidgetRef ref,
    Usuario usuario,
  ) async {
    final otroRol = usuario.esAdmin ? Rol.empleado : Rol.admin;

    final accion = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (contextoHoja) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                usuario.nombre,
                style: Theme.of(contextoHoja).textTheme.titleLarge,
              ),
              subtitle: Text(usuario.rolUsuario.etiqueta),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Cambiar nombre'),
              onTap: () => Navigator.of(contextoHoja).pop('nombre'),
            ),
            ListTile(
              leading: const Icon(Icons.pin_outlined),
              title: const Text('Cambiar PIN'),
              onTap: () => Navigator.of(contextoHoja).pop('pin'),
            ),
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: Text('Convertir en ${otroRol.etiqueta.toLowerCase()}'),
              onTap: () => Navigator.of(contextoHoja).pop('rol'),
            ),
            ListTile(
              leading: Icon(
                usuario.activo ? Icons.block : Icons.check_circle_outline,
              ),
              title: Text(usuario.activo ? 'Desactivar' : 'Activar'),
              subtitle: usuario.activo
                  ? const Text('No podrá ingresar, pero su historial se '
                      'conserva.')
                  : null,
              onTap: () => Navigator.of(contextoHoja).pop('activo'),
            ),
          ],
        ),
      ),
    );
    if (accion == null || !context.mounted) return;

    final repositorio = ref.read(usuariosRepositoryProvider);
    switch (accion) {
      case 'nombre':
        final nombre = await pedirTexto(
          context,
          titulo: 'Cambiar nombre',
          inicial: usuario.nombre,
          etiqueta: 'Nombre',
          largoMaximo: 40,
        );
        if (nombre == null || !context.mounted) return;
        await ejecutarConAviso(
          context,
          () => repositorio.renombrar(usuario, nombre),
          mensajeExito: 'Nombre actualizado',
        );
      case 'pin':
        final pin = await pedirNuevoPin(context, nombre: usuario.nombre);
        if (pin == null || !context.mounted) return;
        await ejecutarConAviso(
          context,
          () => repositorio.cambiarPin(usuario, pin),
          mensajeExito: 'PIN actualizado',
        );
      case 'rol':
        await ejecutarConAviso(
          context,
          () => repositorio.cambiarRol(usuario, otroRol),
          mensajeExito: '${usuario.nombre} ahora es '
              '${otroRol.etiqueta.toLowerCase()}',
        );
      case 'activo':
        await ejecutarConAviso(
          context,
          () => repositorio.cambiarActivo(usuario, !usuario.activo),
          mensajeExito: usuario.activo
              ? '${usuario.nombre} fue desactivado'
              : '${usuario.nombre} fue activado',
        );
    }
  }
}

class _FilaUsuario extends StatelessWidget {
  const _FilaUsuario({
    required this.usuario,
    required this.esYo,
    required this.onTap,
  });

  final Usuario usuario;
  final bool esYo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final partes = <String>[
      usuario.rolUsuario.etiqueta,
      if (!usuario.activo) 'Desactivado',
      if (usuario.ultimoIngreso != null)
        'Último ingreso: ${formatoFechaHora(usuario.ultimoIngreso!)}',
    ];

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: usuario.activo
            ? tema.colorScheme.primary
            : tema.colorScheme.surfaceContainerHighest,
        foregroundColor:
            usuario.activo ? tema.colorScheme.onPrimary : tema.disabledColor,
        child: Text(usuario.nombre.characters.first.toUpperCase()),
      ),
      title: Text(esYo ? '${usuario.nombre} (tú)' : usuario.nombre),
      subtitle: Text(partes.join(' · ')),
      trailing: const Icon(Icons.more_vert),
    );
  }
}
