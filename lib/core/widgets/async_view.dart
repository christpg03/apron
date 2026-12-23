import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Dibuja los tres estados de un dato asíncrono (cargando, error y listo)
/// para no repetir el mismo `when` en cada pantalla.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.data,
    this.loading,
    this.error,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final Widget? loading;
  final Widget Function(Object error)? error;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () =>
          loading ?? const Center(child: CircularProgressIndicator()),
      error: (e, _) =>
          error?.call(e) ??
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Algo salió mal:\n$e', textAlign: TextAlign.center),
            ),
          ),
    );
  }
}
