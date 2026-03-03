import 'package:flutter/material.dart';
import '../models/book.dart';
import 'add_book_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Datos simulados (Mock data) actualizados con el nuevo modelo
  List<Book> books = [
    Book(
      id: '1',
      title: 'Sí, Si Es Contigo',
      author: 'Calle y Poché',
      portadaUrl:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSFtsB9rThyIFXZyPVnd-y8ZwLgEPPvPAsRKQ&s',
      paginasTotales: 315,
      paginaActual: 315,
      estado: BookState.terminado,
    ),
    Book(
      id: '2',
      title: 'El Principito',
      author: 'Antoine de Saint-Exupéry',
      portadaUrl:
          'https://cdn.prod.website-files.com/6034d7d1f3e0f52c50b2adee/681b63dd7d9dbb4c4ce5ae76_WJlUnXLgNrZqh3HN_u7WMEnTVs1tV0qKwtUkvXJ2JTk.jpeg',
      paginasTotales: 96,
      paginaActual: 45,
      estado: BookState.leyendo,
    ),
    Book(
      id: '3',
      title: 'Harry Potter y la Piedra Filosofal',
      author: 'J.K. Rowling',
      portadaUrl:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQQozzHJ-8GhhJaO_V6TTZAMKsSwQkl55YipQ&s',
      paginasTotales: 328,
      paginaActual: 0,
      estado: BookState.pendiente,
    ),
  ];

  // Método para añadir un libro nuevo a la lista
  void _addBook(Book book) {
    setState(() {
      books.add(book);
    });
  }

  // Método para actualizar un libro existente por su id
  void _updateBook(Book updatedBook) {
    setState(() {
      final index = books.indexWhere((book) => book.id == updatedBook.id);
      if (index != -1) {
        books[index] = updatedBook;
      }
    });
  }

  // Constructor de la cuadrícula (GridView) reutilizable para cada pestaña
  Widget _buildBookGrid(List<Book> filteredBooks) {
    if (filteredBooks.isEmpty) {
      return const Center(child: Text('No hay libros en esta sección.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 columnas
        childAspectRatio: 0.65, // Proporción vertical para que parezca un libro
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: filteredBooks.length,
      itemBuilder: (context, index) {
        final book = filteredBooks[index];
        return InkWell(
          onTap: () async {
            final editedBook = await Navigator.push<Book>(
              context,
              MaterialPageRoute(
                builder: (context) => AddBookScreen(book: book),
              ),
            );

            if (editedBook != null) {
              _updateBook(editedBook);
            }
          },
          child: Card(
            clipBehavior: Clip.antiAlias, // Redondea las esquinas de la imagen
            elevation: 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Imagen de fondo (Placeholder)
                Image.network(book.portadaUrl, fit: BoxFit.cover),
                // Gradiente inferior para que el texto sea legible
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black87, Colors.transparent],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          book.author,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                // Indicador de páginas en la esquina
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${book.paginaActual}/${book.paginasTotales}',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Usamos DefaultTabController para manejar las pestañas automáticamente
    return DefaultTabController(
      length: 4, // Tenemos 4 pestañas
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Bookshelf'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          // Añadimos la barra de pestañas al final del AppBar
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Todos'),
              Tab(text: 'Leyendo'),
              Tab(text: 'Terminados'),
              Tab(text: 'Pendientes'),
            ],
          ),
        ),
        // TabBarView muestra el contenido dependiendo de la pestaña seleccionada
        body: TabBarView(
          children: [
            // Pestaña 1: Todos los libros
            _buildBookGrid(books),
            // Pestaña 2: Libros filtrados por estado 'leyendo'
            _buildBookGrid(
              books.where((b) => b.estado == BookState.leyendo).toList(),
            ),
            // Pestaña 3: Libros filtrados por estado 'terminado'
            _buildBookGrid(
              books.where((b) => b.estado == BookState.terminado).toList(),
            ),
            // Pestaña 4: Libros filtrados por estado 'pendiente'
            _buildBookGrid(
              books.where((b) => b.estado == BookState.pendiente).toList(),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final newBook = await Navigator.push<Book>(
              context,
              MaterialPageRoute(builder: (context) => const AddBookScreen()),
            );

            if (newBook != null) {
              _addBook(newBook);
            }
          },
          tooltip: 'Añadir Libro',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
