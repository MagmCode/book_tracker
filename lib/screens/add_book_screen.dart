import 'package:flutter/material.dart';
import '../models/book.dart';

class AddBookScreen extends StatefulWidget {
  final Book? book; // Permite recibir un libro para editarlo

  const AddBookScreen({super.key, this.book});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  // Clave global para validar el formulario
  final _formKey = GlobalKey<FormState>();

  // Variables para guardar lo que el usuario escribe
  String _title = '';
  String _author = '';
  String _portadaUrl = '';
  int _paginasTotales = 0;
  int _paginaActual = 0;

  // Determinamos el estado del libro según las páginas leídas
  BookState _calcularEstado(int actual, int total) {
    if (actual <= 0) return BookState.pendiente;
    if (actual >= total) return BookState.terminado;
    return BookState.leyendo;
  }

  // Función que se ejecuta al presionar "Guardar"
  void _saveForm() {
    // Verificamos si los campos son válidos
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save(); // Guarda los valores en las variables

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      // Creamos el nuevo objeto Book
      final newBook = Book(
        id:
            widget.book?.id ??
            DateTime.now().toString(), // Mantenemos el ID si estamos editando
        title: _title,
        author: _author,
        portadaUrl: _portadaUrl.isNotEmpty
            ? _portadaUrl
            : (widget.book?.portadaUrl ??
                  'https://picsum.photos/seed/$timestamp/200/300'),
        paginasTotales: _paginasTotales,
        paginaActual: _paginaActual,
        estado: _calcularEstado(_paginaActual, _paginasTotales),
      );

      // Regresamos a la pantalla anterior pasando el nuevo libro
      Navigator.pop(context, newBook);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.book == null ? 'Añadir Nuevo Libro' : 'Editar Libro',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                initialValue: widget.book?.title,
                decoration: const InputDecoration(
                  labelText: 'Título del libro',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingresa un título.';
                  }
                  return null;
                },
                onSaved: (value) => _title = value!.trim(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: widget.book?.author,
                decoration: const InputDecoration(
                  labelText: 'Autor',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingresa el autor.';
                  }
                  return null;
                },
                onSaved: (value) => _author = value!.trim(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: widget.book?.portadaUrl,
                decoration: const InputDecoration(
                  labelText: 'URL de la portada',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.image),
                  helperText: 'Ejemplo: https://.../imagen.jpg',
                ),
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return null;
                  }
                  final uri = Uri.tryParse(value.trim());
                  final isHttp =
                      uri != null &&
                      (uri.scheme == 'http' || uri.scheme == 'https');
                  if (!isHttp) {
                    return 'Ingresa una URL válida (http o https).';
                  }
                  return null;
                },
                onSaved: (value) => _portadaUrl = value?.trim() ?? '',
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue:
                          widget.book?.paginasTotales.toString() ?? '',
                      decoration: const InputDecoration(
                        labelText: 'Páginas Totales',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.book),
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Requerido';
                        }
                        if (int.tryParse(value) == null ||
                            int.parse(value) <= 0) {
                          return 'Mayor a 0';
                        }
                        return null;
                      },
                      onSaved: (value) =>
                          _paginasTotales = int.parse(value!.trim()),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      initialValue: widget.book?.paginaActual.toString() ?? '0',
                      decoration: const InputDecoration(
                        labelText: 'Páginas Leídas',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.bookmark),
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Requerido';
                        }
                        if (int.tryParse(value) == null || int.parse(value) < 0) {
                          return 'Mayor a 0';
                        }
                        return null;
                      },
                      onSaved: (value) =>
                          _paginaActual = int.parse(value!.trim()),
                      onFieldSubmitted: (_) => _saveForm(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _saveForm,
                icon: const Icon(Icons.save),
                label: const Text('Guardar Libro'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
