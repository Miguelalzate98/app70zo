import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/errores.dart';
import 'acceso_providers.dart';
import 'pin.dart';
import 'rol.dart';
import 'widgets_pin.dart';

/// Primera pantalla: crear el administrador (la primera vez) o ingresar
/// con el PIN.
class PantallaAcceso extends ConsumerWidget {
  const PantallaAcceso({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarios = ref.watch(usuariosActivosProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: usuarios.when(
                loading: () => const CircularProgressIndicator(),
                error: (error, _) =>
                    Text('No se pudieron cargar los usuarios: $error'),
                data: (lista) => lista.isEmpty
                    ? const _CrearAdministrador()
                    : _Ingreso(usuarios: lista),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.subtitulo});

  final String subtitulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      children: [
        Text(
          '70zo',
          style: tema.textTheme.displayMedium?.copyWith(
            color: tema.colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitulo,
          textAlign: TextAlign.center,
          style: tema.textTheme.titleMedium,
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Ingreso con PIN
// ---------------------------------------------------------------------------

class _Ingreso extends ConsumerStatefulWidget {
  const _Ingreso({required this.usuarios});

  final List<Usuario> usuarios;

  @override
  ConsumerState<_Ingreso> createState() => _IngresoState();
}

class _IngresoState extends ConsumerState<_Ingreso> {
  String? _seleccionadoId;
  String _pin = '';
  String? _mensaje;
  bool _verificando = false;
  int _fallos = 0;
  DateTime? _bloqueadoHasta;
  Timer? _reloj;

  @override
  void initState() {
    super.initState();
    if (widget.usuarios.length == 1) {
      _seleccionadoId = widget.usuarios.first.id;
    }
  }

  @override
  void didUpdateWidget(covariant _Ingreso oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sigue = widget.usuarios.any((u) => u.id == _seleccionadoId);
    if (!sigue) {
      _seleccionadoId =
          widget.usuarios.length == 1 ? widget.usuarios.first.id : null;
      _pin = '';
    }
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  Usuario? get _seleccionado {
    for (final usuario in widget.usuarios) {
      if (usuario.id == _seleccionadoId) return usuario;
    }
    return null;
  }

  bool get _bloqueado =>
      _bloqueadoHasta != null && DateTime.now().isBefore(_bloqueadoHasta!);

  void _elegir(Usuario usuario) {
    setState(() {
      _seleccionadoId = usuario.id;
      _pin = '';
      _mensaje = null;
    });
  }

  void _agregarDigito(String digito) {
    if (_bloqueado || _verificando || _pin.length >= largoPin) return;
    setState(() {
      _pin += digito;
      _mensaje = null;
    });
    if (_pin.length == largoPin) _verificar();
  }

  void _borrar() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _verificar() async {
    final usuario = _seleccionado;
    if (usuario == null) return;

    setState(() => _verificando = true);
    try {
      final resultado =
          await ref.read(usuariosRepositoryProvider).ingresar(usuario, _pin);
      if (!mounted) return;

      if (resultado != null) {
        ref.read(sesionProvider.notifier).iniciar(resultado);
        return;
      }

      _fallos++;
      _pin = '';
      if (_fallos >= intentosAntesDeBloquear) {
        _fallos = 0;
        _bloquear();
      } else {
        final quedan = intentosAntesDeBloquear - _fallos;
        _mensaje = 'PIN incorrecto. Te quedan $quedan intentos.';
      }
    } on ErrorValidacion catch (error) {
      _pin = '';
      _mensaje = error.mensaje;
    } catch (error) {
      _pin = '';
      _mensaje = 'No se pudo verificar el PIN: $error';
    } finally {
      if (mounted) setState(() => _verificando = false);
    }
  }

  void _bloquear() {
    _bloqueadoHasta = DateTime.now().add(duracionBloqueo);
    _reloj?.cancel();
    _reloj = Timer.periodic(const Duration(seconds: 1), (reloj) {
      if (!mounted) {
        reloj.cancel();
        return;
      }
      setState(() {
        if (!_bloqueado) {
          reloj.cancel();
          _bloqueadoHasta = null;
          _mensaje = null;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final seleccionado = _seleccionado;

    String? aviso = _mensaje;
    if (_bloqueado) {
      final segundos =
          _bloqueadoHasta!.difference(DateTime.now()).inSeconds + 1;
      aviso = 'Demasiados intentos. Espera $segundos segundos.';
    }

    return Column(
      children: [
        const _Logo(subtitulo: '¿Quién eres?'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final usuario in widget.usuarios)
              ChoiceChip(
                label: Text(usuario.nombre),
                avatar: Icon(
                  usuario.esAdmin ? Icons.shield_outlined : Icons.person_outline,
                  size: 18,
                ),
                selected: usuario.id == _seleccionadoId,
                onSelected: (_) => _elegir(usuario),
              ),
          ],
        ),
        const SizedBox(height: 32),
        if (seleccionado != null) ...[
          Text(
            'PIN de ${seleccionado.nombre}',
            style: tema.textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          PuntosPin(cantidad: _pin.length),
          SizedBox(
            height: 48,
            child: Center(
              child: aviso == null
                  ? null
                  : Text(
                      aviso,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: tema.colorScheme.error),
                    ),
            ),
          ),
          TecladoPin(
            habilitado: !_bloqueado && !_verificando,
            onDigito: _agregarDigito,
            onBorrar: _borrar,
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Primer uso: crear el administrador
// ---------------------------------------------------------------------------

class _CrearAdministrador extends ConsumerStatefulWidget {
  const _CrearAdministrador();

  @override
  ConsumerState<_CrearAdministrador> createState() =>
      _CrearAdministradorState();
}

class _CrearAdministradorState extends ConsumerState<_CrearAdministrador> {
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _pin = TextEditingController();
  final _confirmacion = TextEditingController();
  bool _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _pin.dispose();
    _confirmacion.dispose();
    super.dispose();
  }

  Future<void> _crear() async {
    if (!_formulario.currentState!.validate()) return;

    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final usuario = await ref
          .read(usuariosRepositoryProvider)
          .crearPrimerAdministrador(nombre: _nombre.text, pin: _pin.text);
      if (!mounted) return;
      ref.read(sesionProvider.notifier).iniciar(usuario);
    } on ErrorValidacion catch (error) {
      mensajero.showSnackBar(SnackBar(content: Text(error.mensaje)));
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo crear el usuario: $error')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formulario,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Logo(
            subtitulo: 'Bienvenido. Crea el usuario administrador: '
                'podrá cambiar ajustes, precios y agregar a los empleados.',
          ),
          TextFormField(
            controller: _nombre,
            decoration: const InputDecoration(labelText: 'Tu nombre'),
            textCapitalization: TextCapitalization.words,
            maxLength: 40,
            validator: (valor) => (valor ?? '').trim().isEmpty
                ? 'Escribe tu nombre.'
                : null,
          ),
          CampoPin(
            controlador: _pin,
            etiqueta: 'PIN de $largoPin números',
            validador: (valor) => validarPin(valor ?? ''),
          ),
          const SizedBox(height: 8),
          CampoPin(
            controlador: _confirmacion,
            etiqueta: 'Repite el PIN',
            validador: (valor) =>
                valor == _pin.text ? null : 'Los PIN no coinciden.',
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _guardando ? null : _crear,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Crear y entrar'),
            ),
          ),
        ],
      ),
    );
  }
}
