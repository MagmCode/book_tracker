import 'package:flutter/material.dart';

// 1. NUESTRO MODELO DE DATOS
// Lo ponemos aquí para tener todo en un solo archivo por ahora.
class Book {
  String title;
  String author;
  double progress;

  Book({
    required this.title,
    required this.author,
    this.progress = 0.0,
  });
}

void main() {
  runApp(const BookTrackerApp());
}

// 2. CONFIGURACIÓN PRINCIPAL DE LA APP
class BookTrackerApp extends StatelessWidget {
  const BookTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Book Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// 3. NUESTRA PANTALLA PRINCIPAL
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Aquí están tus libros (puedes modificar los títulos si quieres)
  List<Book> myBooks = [
    Book(title: 'Hábitos Atómicos', author: 'James Clear', progress: 0.5),
    Book(title: 'Clean Code', author: 'Robert C. Martin', progress: 0.2),
    Book(title: 'El Señor de los Anillos', author: 'J.R.R. Tolkien', progress: 0.8),
    Book(title: 'Sí, Si Es Contigo', author: 'Calle y Poché', progress: 0.3),
    Book(title: 'Harry Potter', author: 'J.K. Rowling', progress: 0.3),
  ];

  // Controladores para capturar el texto que escriba el usuario
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();

  // Función para mostrar la ventana emergente de agregar libro
  void _showAddBookDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Agregar Nuevo Libro'),
          content: Column(
            mainAxisSize: MainAxisSize.min, // Para que la columna no ocupe toda la pantalla
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título del libro',
                  border: OutlineInputBorder(), // Le da un borde bonito
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _authorController,
                decoration: const InputDecoration(
                  labelText: 'Autor',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            // Botón de Cancelar
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Cierra el diálogo
                // Limpiamos los campos de texto
                _titleController.clear();
                _authorController.clear();
              },
              child: const Text('Cancelar'),
            ),
            // Botón de Agregar
            ElevatedButton(
              onPressed: () {
                // Validamos que los campos no estén vacíos
                if (_titleController.text.isNotEmpty && _authorController.text.isNotEmpty) {
                  // setState le avisa a Flutter que debe reconstruir la pantalla
                  setState(() {
                    myBooks.add(
                      Book(
                        title: _titleController.text,
                        author: _authorController.text,
                        progress: 0.0, // Empieza en 0%
                      ),
                    );
                  });
                  // Limpiamos y cerramos
                  _titleController.clear();
                  _authorController.clear();
                  Navigator.pop(context);
                } else {
                  // MOSTRAMOS UN MENSAJE DE ERROR SI FALTAN DATOS
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Por favor, ingresa el título y el autor.'),
                      backgroundColor: Colors.redAccent,
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Agregar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- EL ENCABEZADO CORREGIDO ---
      appBar: AppBar(
        title: const Text('Mi Biblioteca', style: TextStyle(color: Colors.white)),
        // Usamos el color primario del tema para el fondo
        backgroundColor: Theme.of(context).colorScheme.primary, 
        elevation: 4, // Le da una pequeña sombra estilo Material
        shadowColor: Colors.black45,
      ),
      
      // --- LA LISTA DE LIBROS ---
      // ListView.builder es el Widget estándar para listas dinámicas
      body: ListView.builder(
        itemCount: myBooks.length,
        itemBuilder: (context, index) {
          final book = myBooks[index]; // Obtenemos el libro actual
          
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título del libro
                  Text(
                    book.title,
                    style: const TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.bold
                    ),
                  ),
                  const SizedBox(height: 4), // Espaciador vertical
                  
                  // Autor
                  Text(
                    book.author,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                  
                  // Fila con la barra de progreso y el porcentaje
                  Row(
                    children: [
                      // Expanded hace que la barra tome todo el espacio disponible
                      Expanded(
                        child: LinearProgressIndicator(
                          value: book.progress, // Va de 0.0 a 1.0
                          backgroundColor: Colors.grey[200],
                          color: Theme.of(context).colorScheme.primary,
                          minHeight: 8, // Hace la barra un poco más gruesa
                          borderRadius: BorderRadius.circular(4), // Bordes redondeados
                        ),
                      ),
                      const SizedBox(width: 16), // Espacio entre barra y texto
                      // Multiplicamos por 100 y quitamos decimales para mostrar el %
                      Text(
                        '${(book.progress * 100).toInt()}%',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
      
      // --- BOTÓN FLOTANTE ---
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Llamamos a nuestra nueva función al presionar el botón
          _showAddBookDialog();
        },
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}