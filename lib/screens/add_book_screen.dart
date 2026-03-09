import 'package:flutter/material.dart';
import '../models/book.dart';

class AddBookScreen extends StatefulWidget {
  final Book? book;

  const AddBookScreen({super.key, this.book});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  // Estado para controlar si vemos el buscador o el formulario manual
  bool _isManualForm = false;

  final _formKey = GlobalKey<FormState>();

  // Variables del formulario
  String _title = '';
  String _author = '';
  String _portadaUrl = '';
  String _editorial = '';
  String _idioma = '';
  String _sinopsis = '';
  int _paginasTotales = 0;
  int _paginaActual = 0;
  BookState _estadoActual = BookState.pendiente;

  @override
  void initState() {
    super.initState();
    // Si entramos a editar un libro existente, abrimos el formulario directo
    if (widget.book != null) {
      _isManualForm = true;
      _estadoActual = widget.book!.estado;
    }
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final newBook = Book(
        id: widget.book?.id ?? timestamp.toString(),
        title: _title,
        author: _author,
        portadaUrl: _portadaUrl.isNotEmpty ? _portadaUrl : 'https://picsum.photos/seed/$timestamp/200/300',
        paginasTotales: _paginasTotales,
        paginaActual: _paginaActual,
        estado: _estadoActual,
        editorial: _editorial,
        idioma: _idioma,
        sinopsis: _sinopsis,
      );

      Navigator.pop(context, newBook);
    }
  }

  // --- VISTA 1: Buscador Global (Simulado) ---
  Widget _buildSearchView() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar título, autor o ISBN...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.grey[200],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Botón para entrar al registro manual
              Container(
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, shape: BoxShape.circle),
                child: IconButton(
                  icon: const Icon(Icons.edit_note, color: Colors.white),
                  tooltip: 'Añadir Manualmente',
                  onPressed: () => setState(() => _isManualForm = true),
                ),
              )
            ],
          ),
        ),
        const Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 60, color: Colors.grey),
                SizedBox(height: 16),
                Text('Busca un libro en la base global\no presiona el botón para añadirlo manualmente.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        )
      ],
    );
  }

  // --- VISTA 2: Formulario Completo Manual ---
  Widget _buildManualForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Botón para volver al buscador (solo si es nuevo libro)
            if (widget.book == null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _isManualForm = false),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Volver al buscador'),
                ),
              ),
            
            // Selector de Portada (Simulado)
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 120, height: 180,
                    decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)),
                    child: widget.book?.portadaUrl != null 
                        ? Image.network(widget.book!.portadaUrl, fit: BoxFit.cover) 
                        : const Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
                  ),
                  Positioned(
                    bottom: -10, right: -10,
                    child: IconButton(icon: const Icon(Icons.camera_alt, color: Colors.deepPurple), onPressed: () {}),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Campos Básicos
            TextFormField(
              initialValue: widget.book?.title,
              decoration: const InputDecoration(labelText: 'Título del libro', border: OutlineInputBorder(), prefixIcon: Icon(Icons.title)),
              validator: (v) => v!.trim().isEmpty ? 'Requerido' : null,
              onSaved: (v) => _title = v!.trim(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: widget.book?.author,
              decoration: const InputDecoration(labelText: 'Autor', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
              validator: (v) => v!.trim().isEmpty ? 'Requerido' : null,
              onSaved: (v) => _author = v!.trim(),
            ),
            const SizedBox(height: 16),
            
            // --- NUEVOS CAMPOS ---
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: widget.book?.editorial,
                    decoration: const InputDecoration(labelText: 'Editorial', border: OutlineInputBorder()),
                    onSaved: (v) => _editorial = v?.trim() ?? '',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    initialValue: widget.book?.idioma,
                    decoration: const InputDecoration(labelText: 'Idioma', border: OutlineInputBorder()),
                    onSaved: (v) => _idioma = v?.trim() ?? '',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Páginas y Estado
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: widget.book?.paginasTotales.toString() ?? '',
                    decoration: const InputDecoration(labelText: 'Págs. Totales', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Inválido' : null,
                    onSaved: (v) => _paginasTotales = int.parse(v!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<BookState>(
                    value: _estadoActual,
                    decoration: const InputDecoration(labelText: 'Estado', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: BookState.pendiente, child: Text('Por Leer')),
                      DropdownMenuItem(value: BookState.leyendo, child: Text('Leyendo')),
                      DropdownMenuItem(value: BookState.terminado, child: Text('Leído')),
                      DropdownMenuItem(value: BookState.abandonado, child: Text('Abandonado')),
                    ],
                    onChanged: (val) => setState(() => _estadoActual = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // URL y Sinopsis
            TextFormField(
              initialValue: widget.book?.portadaUrl,
              decoration: const InputDecoration(labelText: 'URL de Portada', border: OutlineInputBorder(), prefixIcon: Icon(Icons.link)),
              onSaved: (v) => _portadaUrl = v?.trim() ?? '',
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: widget.book?.sinopsis,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Sinopsis', border: OutlineInputBorder(), alignLabelWithHint: true),
              onSaved: (v) => _sinopsis = v?.trim() ?? '',
            ),

            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _saveForm,
              icon: const Icon(Icons.save),
              label: const Text('Guardar Libro'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Colors.white),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book == null ? 'Añadir Libro' : 'Editar Libro'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: _isManualForm ? _buildManualForm() : _buildSearchView(),
    );
  }
}