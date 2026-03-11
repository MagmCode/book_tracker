import 'package:flutter/material.dart';
import '../models/book.dart';
import 'add_book_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Datos simulados (Mock Data)
  List<Book> books = [
    Book(
      id: '1',
      title: 'Sí, Si Es Contigo',
      author: 'Calle y Poché',
      portadaUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSFtsB9rThyIFXZyPVnd-y8ZwLgEPPvPAsRKQ&s',
      paginasTotales: 432,
      paginaActual: 33,
      estado: BookState.leyendo,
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

  void _addBook(Book book) {
    setState(() => books.add(book));
  }

  // Método para mostrar el menú inferior (Bottom Sheet)
  void _showAddBookMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF23262D),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10))),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Add a book', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const Divider(color: Colors.white10, height: 1),
            ListTile(
              leading: const Icon(Icons.search, color: Colors.white70),
              title: const Text('By search', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _navigateTo(const SearchBookScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code_scanner, color: Colors.white70),
              title: const Text('By barcode', style: TextStyle(color: Colors.white)),
              onTap: () { Navigator.pop(context); }, // Función pendiente
            ),
            ListTile(
              leading: const Icon(Icons.keyboard, color: Colors.white70),
              title: const Text('By input', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _navigateTo(const ManualBookFormScreen());
              },
            ),
            const SizedBox(height: 20),
          ],
        );
      }
    );
  }

  // NUEVO: Navegador para las pantallas de agregar libro
  Future<void> _navigateTo(Widget screen) async {
    final newBook = await Navigator.push<Book>(context, MaterialPageRoute(builder: (context) => screen));
    if (newBook != null) _addBook(newBook);
  }


  // --- COMPONENTES AUXILIARES ---

  Widget _buildSectionTitle(String title, {String? actionText}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                bottom: 2, left: 0, right: -5,
                child: Container(
                  height: 10,
                  color: const Color(0xFF243B53).withOpacity(0.8), // Subrayado azul oscuro
                ),
              ),
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w400),
              ),
            ],
          ),
          if (actionText != null)
            Text(actionText, style: const TextStyle(color: Colors.blueAccent, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildCardBase({required Widget child, double? height, EdgeInsetsGeometry? padding}) {
    return Container(
      height: height,
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF23262D),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.05)), // Borde sutil en lugar de sombra
      ),
      child: child,
    );
  }

  // --- SECCIONES PRINCIPALES ---

  // 1. Cabecera
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 60, bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome :)',
                style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8),
              Text(
                'What book did you read today?',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white70, size: 28),
            onPressed: () {},
          )
        ],
      ),
    );
  }

  // 2. Carrusel Horizontal (Add Book + Libros Leyendo)
  Widget _buildTopCarousel() {
    final readingBooks = books.where((b) => b.estado == BookState.leyendo).toList();
    
    return SizedBox(
      height: 290, 
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.88),
        itemCount: readingBooks.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) return _buildAddBookCard();
          return _buildReadingCard(readingBooks[index - 1]);
        },
      ),
    );
  }

  Widget _buildAddBookCard() {
    return GestureDetector(
      onTap: _showAddBookMenu, // Conectamos el toque con el menú inferior
      child: Container(
      margin: const EdgeInsets.only(right: 15, top: 30, bottom: 10),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2E35),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(100), 
        ),
        // OPTIMIZACIÓN: Se eliminó BoxShadow que causaba crasheos en el emulador
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0, bottom: 0,
            child: Icon(Icons.add, size: 80, color: Colors.white.withOpacity(0.05)),
          ),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, // Limitamos crecimiento en Stack
            children: [
              Text('Add a book', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Is there a book you are reading?', style: TextStyle(color: Colors.white54, fontSize: 15)),
            ],
          ),
          const Positioned(
            bottom: -10, right: -10,
            child: Icon(Icons.add, color: Color(0xFF5D6980), size: 100),
          )
        ],
      ),
      )
    );
  }

  Widget _buildReadingCard(Book book) {
    return Container(
      margin: const EdgeInsets.only(right: 15),
      child: Column(
        children: [
          // Progreso y Día
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Day 40', style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w600, fontSize: 15)),
                Row(
                  children: [
                    Text('p. ${book.paginaActual} ', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    Text('/ ${book.paginasTotales} ', style: const TextStyle(color: Colors.white54, fontSize: 13)),
                    const Icon(Icons.edit, color: Colors.white54, size: 14),
                  ],
                ),
              ],
            ),
          ),
          // Tarjeta del libro
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2E35),
                borderRadius: BorderRadius.circular(20),
                // OPTIMIZACIÓN: Se eliminó BoxShadow para rendimiento
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Stack(
                children: [
                  // Bookmark Ribbon
                  Positioned(
                    left: 20, top: 0,
                    child: Icon(Icons.bookmark, color: Colors.blue[400], size: 45),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 25), // Espacio para el bookmark
                        Text(
                          book.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              // OPTIMIZACIÓN DE MEMORIA: cacheWidth
                              child: Image.network(book.portadaUrl, width: 80, height: 120, fit: BoxFit.cover, cacheWidth: 240),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              // Altura firme para no romper el layout del Spacer
                              child: SizedBox(
                                height: 120, 
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('From 1/29/2026', style: TextStyle(color: Colors.white70, fontSize: 14)),
                                    const Text('First reading', style: TextStyle(color: Colors.white54, fontSize: 14)),
                                    const SizedBox(height: 10),
                                    const Row(
                                      children: [
                                        Icon(Icons.note, color: Colors.white54, size: 16),
                                        SizedBox(width: 5),
                                        Text('0 notes', style: TextStyle(color: Colors.white54, fontSize: 14)),
                                      ],
                                    ),
                                    const Spacer(),
                                    // Botones de acción
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(color: const Color(0xFF3B5B84), borderRadius: BorderRadius.circular(10)),
                                          child: const Icon(Icons.timer_outlined, color: Colors.white, size: 20),
                                        ),
                                        const SizedBox(width: 10),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(color: const Color(0xFF3B5B84), borderRadius: BorderRadius.circular(10)),
                                          child: const Icon(Icons.post_add, color: Colors.white, size: 20),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 3. Píldora de "You are reading X books"
  Widget _buildReadingPill() {
    final readingBooks = books.where((b) => b.estado == BookState.leyendo).toList();
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF23262D),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'You are reading ${readingBooks.length} books.',
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
          SizedBox(
            width: 80, height: 35,
            child: Stack(
              children: List.generate(
                readingBooks.length > 3 ? 3 : readingBooks.length,
                (index) => Positioned(
                  right: index * 20.0,
                  child: Container(
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF23262D), width: 2)),
                    // OPTIMIZACIÓN DE MEMORIA: ResizeImage
                    child: CircleAvatar(
                      radius: 16, 
                      backgroundImage: ResizeImage(NetworkImage(readingBooks[index].portadaUrl), width: 100),
                    ),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  // 4. Books to read later
  Widget _buildReadLaterSection() {
    final pendingBooks = books.where((b) => b.estado == BookState.pendiente).toList();

    return Column(
      children: [
        _buildSectionTitle('Books to read later', actionText: 'More'),
        const SizedBox(height: 15),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: pendingBooks.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Container(
                  width: 70, margin: const EdgeInsets.only(right: 15),
                  decoration: BoxDecoration(color: const Color(0xFF23262D), shape: BoxShape.circle, border: Border.all(color: Colors.white10)),
                  child: const Icon(Icons.add, color: Colors.white54),
                );
              }
              final book = pendingBooks[index - 1];
              return Padding(
                padding: const EdgeInsets.only(right: 15),
                // OPTIMIZACIÓN DE MEMORIA: ResizeImage
                child: CircleAvatar(
                  radius: 35, 
                  backgroundImage: ResizeImage(NetworkImage(book.portadaUrl), width: 150), 
                  backgroundColor: Colors.grey[900],
                ),
              );
            },
          ),
        )
      ],
    );
  }

  // 5. Componentes de cuadrícula (Wishlist, Purchased, Paused, etc.)
  Widget _buildGridStatCard(String title, String subtitle, IconData bgIcon) {
    return _buildCardBase(
      height: 130, 
      padding: EdgeInsets.zero,
      child: Stack(
        alignment: Alignment.centerLeft, // Asegura que el contenido quede centrado a la izquierda
        children: [
          Positioned(bottom: -10, right: -10, child: Icon(bgIcon, size: 70, color: Colors.white.withOpacity(0.04))),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
                const SizedBox(height: 5),
                Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 6. Todas las Tarjetas Estadísticas Intermedias
  Widget _buildStatSections() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Wishlist & Purchased
          Row(
            children: [
              Expanded(child: _buildGridStatCard('Wishlist', '2 books', Icons.favorite)),
              const SizedBox(width: 15),
              Expanded(child: _buildGridStatCard('Purchased\nbooks', 'There are no\nbooks.', Icons.payments)),
            ],
          ),
          const SizedBox(height: 15),
          
          // Book Calendar
          _buildCardBase(
            child: Stack(
              children: [
                Positioned(bottom: -20, right: -10, child: Icon(Icons.calendar_month, size: 90, color: Colors.white.withOpacity(0.04))),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // Prevención de expansión infinita en Stack
                  children: [
                    Text('Book Calendar', style: TextStyle(color: Colors.white, fontSize: 18)),
                    SizedBox(height: 5),
                    Text('How much have you read this month?', style: TextStyle(color: Colors.white54, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),

          // Streak
          _buildCardBase(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.local_fire_department, color: Colors.red[500], size: 30),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Streak', style: TextStyle(color: Colors.white, fontSize: 16)),
                        Text('0 days', style: TextStyle(color: Colors.white54, fontSize: 13)),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].map((day) {
                    bool isToday = day == 'Mon';
                    return Column(
                      children: [
                        Container(
                          width: 25, height: 25,
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white24)),
                        ),
                        const SizedBox(height: 5),
                        Text(day, style: TextStyle(color: isToday ? Colors.blueAccent : Colors.white54, fontSize: 11)),
                      ],
                    );
                  }).toList(),
                )
              ],
            ),
          ),
          const SizedBox(height: 15),

          // Daily Statistics
          _buildCardBase(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily statistics', style: TextStyle(color: Colors.white, fontSize: 18)),
                    SizedBox(height: 5),
                    Text('3/9/2026', style: TextStyle(color: Colors.white54, fontSize: 14)),
                    SizedBox(height: 15),
                    Row(
                      children: [
                        Icon(Icons.folder_open, color: Colors.white54, size: 16),
                        SizedBox(width: 5),
                        Text('There are no read records.', style: TextStyle(color: Colors.white54, fontSize: 13)),
                      ],
                    )
                  ],
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(width: 50, height: 50, child: CircularProgressIndicator(value: 0, backgroundColor: Colors.white10, color: Colors.blue[400])),
                    const Text('0%', style: TextStyle(color: Colors.white, fontSize: 14)),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 15),

          // Annual Statistics
          _buildCardBase(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Annual statistics', style: TextStyle(color: Colors.white, fontSize: 18)),
                        SizedBox(height: 5),
                        Text('5 books read.', style: TextStyle(color: Colors.white54, fontSize: 14)),
                      ],
                    ),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(width: 45, height: 45, child: CircularProgressIndicator(value: 0.16, backgroundColor: Colors.white10, color: Colors.blue[400])),
                        const Text('16%', style: TextStyle(color: Colors.white, fontSize: 12)),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 25),
                // Gráfico simulado
                SizedBox(
                  height: 100,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(12, (index) {
                      return Container(
                        width: 15,
                        height: index == 1 ? 90 : 5, // Simular un mes con lectura
                        decoration: BoxDecoration(
                          color: index == 1 ? Colors.white70 : Colors.white10,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 10),
                Container(height: 8, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(4)))
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 7. Rewind
  Widget _buildRewindSection() {
    return Column(
      children: [
        _buildSectionTitle('Rewind'),
        const SizedBox(height: 15),
        SizedBox(
          height: 70,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              _buildRewindCircle('2026', Colors.grey),
              _buildRewindCircle('2025', Colors.pink),
              _buildRewindCircle('2024', Colors.purple),
              _buildRewindCircle('2023', Colors.indigo),
              _buildRewindCircle('2022', Colors.green),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildRewindCircle(String year, Color color) {
    return Container(
      width: 70, margin: const EdgeInsets.only(right: 15),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withOpacity(0.5), width: 3),
        color: const Color(0xFF23262D),
      ),
      child: Center(
        child: Text(year, style: TextStyle(color: year == '2026' ? Colors.white54 : Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // 8. Colecciones y Finales
  Widget _buildBottomSections() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardBase(
            child: Stack(
              children: [
                Positioned(bottom: -20, right: -10, child: Icon(Icons.tag, size: 90, color: Colors.white.withOpacity(0.04))),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // Prevención OOM
                  children: [
                    Text('Tag statistics', style: TextStyle(color: Colors.white, fontSize: 18)),
                    SizedBox(height: 5),
                    Text('113 tags', style: TextStyle(color: Colors.white54, fontSize: 14)),
                  ],
                ),
              ],
            )
          ),
          const SizedBox(height: 25),

          _buildSectionTitle('Collections', actionText: 'More'),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _buildCardBase(
                  height: 130, padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                       const Row(
                        children: [
                           Icon(Icons.collections_bookmark, color: Colors.blueAccent, size: 40),
                        ],
                      ),
                      const Spacer(),
                      const Text('Read', style: TextStyle(color: Colors.white, fontSize: 16)),
                      const Text('66 books', style: TextStyle(color: Colors.white54, fontSize: 13)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _buildCardBase(
                  height: 130, padding: const EdgeInsets.all(15),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                           Icon(Icons.library_books, color: Colors.orangeAccent, size: 40),
                        ],
                      ),
                      Spacer(),
                      Text('Físicos', style: TextStyle(color: Colors.white, fontSize: 16)),
                      Text('24 books', style: TextStyle(color: Colors.white54, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),

          _buildSectionTitle('Series', actionText: 'More'),
          const SizedBox(height: 15),
          const Text('There are no series.', style: TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 25),

          Row(
            children: [
              Expanded(child: _buildGridStatCard('Paused\nbooks', 'There are no\nbooks.', Icons.pause)),
              const SizedBox(width: 15),
              Expanded(child: _buildGridStatCard('Books gave\nup reading', 'There are no\nbooks.', Icons.flag)),
            ],
          ),
          const SizedBox(height: 15),

          _buildCardBase(
            child: Stack(
              children: [
                Positioned(bottom: -20, right: -10, child: Icon(Icons.menu_book, size: 90, color: Colors.white.withOpacity(0.04))),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // Prevención OOM
                  children: [
                    Text('My Library', style: TextStyle(color: Colors.white, fontSize: 18)),
                    SizedBox(height: 5),
                    Text('162 books', style: TextStyle(color: Colors.white54, fontSize: 14)),
                  ],
                ),
              ],
            )
          ),
        ],
      ),
    );
  }

  // --- BUILD PRINCIPAL ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF13151A), 
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                _buildTopCarousel(),
                _buildReadingPill(),
                _buildReadLaterSection(),
                const SizedBox(height: 25),
                _buildStatSections(),
                const SizedBox(height: 25),
                _buildRewindSection(),
                const SizedBox(height: 25),
                _buildBottomSections(),
                const SizedBox(height: 120), // Espacio extra para el Bottom Nav Bar
              ],
            ),
          ),
          // Navbar flotante
          Positioned(
            bottom: 20, left: 20, right: 20,
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: const Color(0xFF23262D),
                borderRadius: BorderRadius.circular(35),
                // OPTIMIZACIÓN: Se eliminó el BoxShadow del NavBar para rendimiento
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _navIcon(Icons.auto_stories, isActive: true),
                  _navIcon(Icons.lightbulb_outline),
                  _navIcon(Icons.stars_outlined),
                  _navIcon(Icons.person_outline),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _navIcon(IconData icon, {bool isActive = false}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: isActive ? const BoxDecoration(
        color: Color(0xFF4A566B),
        shape: BoxShape.circle,
      ) : null,
      child: Icon(icon, color: isActive ? Colors.white : Colors.white54, size: 28),
    );
  }
}