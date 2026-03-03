// Definimos los posibles estados de un libro
enum BookState { pendiente, leyendo, terminado }

// Definición básica de lo que es un Libro en nuestra app
class Book {
  final String id;
  final String title;
  final String author;
  final String portadaUrl; // URL de la imagen de portada
  final int paginasTotales;
  final int paginaActual;
  final BookState estado; // Nuevo estado reemplazando a isRead

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.portadaUrl,
    required this.paginasTotales,
    this.paginaActual = 0, // Por defecto empieza en la página 0
    this.estado = BookState.pendiente, // Por defecto está pendiente
  });

  // Método de conveniencia para copiar un libro cambiando solo algunos valores
  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? portadaUrl,
    int? paginasTotales,
    int? paginaActual,
    BookState? estado,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      portadaUrl: portadaUrl ?? this.portadaUrl,
      paginasTotales: paginasTotales ?? this.paginasTotales,
      paginaActual: paginaActual ?? this.paginaActual,
      estado: estado ?? this.estado,
    );
  }
}