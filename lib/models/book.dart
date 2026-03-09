// Definimos los posibles estados de lectura
enum BookState { pendiente, leyendo, terminado, abandonado}

// Definicion de la entidad Libro con todos los campos profesionales
class Book {
  final String id; // Identificador único del libro
  final String title; // Título del libro
  final String author; // Autor del libro
  final String portadaUrl; // URL de la portada del libro
  final String editorial; // editorial del libro
  final String idioma; // idioma del libro
  final String sinopsis; // sinopsis del libro
  final int paginasTotales; // Número total de páginas del libro
  final int paginaActual; // Página actual que se está leyendo
  final BookState estado; // Estado de lectura del libro


Book({
  required this.id,
  required this.title,
  required this.author,
  required this.portadaUrl,
  required this.paginasTotales,
  this.paginaActual = 0,
  this.estado = BookState.pendiente,
  this.editorial = '',
  this.idioma = '',
  this.sinopsis = '',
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
  String? editorial,
  String? idioma,
  String? sinopsis,
}) {
  return Book(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author ?? this.author,
    portadaUrl: portadaUrl ?? this.portadaUrl,
    paginasTotales: paginasTotales ?? this.paginasTotales,
    paginaActual: paginaActual ?? this.paginaActual,
    estado: estado ?? this.estado,
    idioma: idioma ?? this.idioma, 
    sinopsis: sinopsis ?? this.sinopsis
  );
}
}
