import 'dart:math';
import 'package:flutter/material.dart';
import '../models/book.dart';

// =====================================================================
// PANTALLA 1: BUSCADOR DE LIBROS (CON ANIMACIÓN FLOTANTE)
// =====================================================================
class SearchBookScreen extends StatefulWidget {
  const SearchBookScreen({super.key});

  @override
  State<SearchBookScreen> createState() => _SearchBookScreenState();
}

class _SearchBookScreenState extends State<SearchBookScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  // Resultados mockeados de la búsqueda general
  final List<Map<String, dynamic>> _mockResults = [
    {
      'title': '¿Y si no es conmigo?',
      'author': 'Calle y Poché\nMONTENA',
      'cover': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSFtsB9rThyIFXZyPVnd-y8ZwLgEPPvPAsRKQ&s',
      'inLibrary': true, // Para la franja azul
    },
    {
      'title': 'Calle y Poché ¿Y si no es conmigo? / What if it\'s not meant to...',
      'author': 'Calle y Poché',
      'cover': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSFtsB9rThyIFXZyPVnd-y8ZwLgEPPvPAsRKQ&s',
      'inLibrary': false,
    },
    {
      'title': '¿Y si no es conmigo?',
      'author': 'Calle',
      'cover': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSFtsB9rThyIFXZyPVnd-y8ZwLgEPPvPAsRKQ&s',
      'inLibrary': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF13151A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white54),
            onPressed: () {},
          )
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Text(
              'Search a book!',
              style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w500),
            ),
          ),
          
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2A2E35),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                onChanged: (val) {
                  setState(() {
                    _isSearching = val.isNotEmpty;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Enter a book title',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white54),
                  suffixIcon: _isSearching
                      ? IconButton(
                          icon: const Icon(Icons.close, color: Colors.white54, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _isSearching = false);
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),

          // Contenido dinámico (Animación flotante o Resultados)
          Expanded(
            child: _isSearching ? _buildSearchResults() : _buildFloatingAnimation(),
          ),
        ],
      ),
    );
  }

  // Animación de los libros flotantes cuando no hay búsqueda
  Widget _buildFloatingAnimation() {
    return Center(
      child: SizedBox(
        height: 350,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Libro de fondo (opaco)
            Transform.translate(
              offset: const Offset(-40, -50),
              child: Transform.rotate(
                angle: -0.1,
                child: _floatingBook('https://m.media-amazon.com/images/I/81s0B6NYXML._AC_UF1000,1000_QL80_.jpg', opacity: 0.4),
              ),
            ),
            // Libro centro oscuro
            Transform.translate(
              offset: const Offset(40, -10),
              child: Transform.rotate(
                angle: 0.1,
                child: _floatingBook('https://m.media-amazon.com/images/I/91p56vOqYSL._AC_UF1000,1000_QL80_.jpg', opacity: 0.6),
              ),
            ),
            // Libro principal al frente
            Transform.translate(
              offset: const Offset(-20, 50),
              child: Transform.rotate(
                angle: -0.05,
                child: _floatingBook('https://m.media-amazon.com/images/I/81c+zX8e+2L._AC_UF1000,1000_QL80_.jpg', opacity: 1.0, isFront: true),
              ),
            ),
            // Libro inferior derecho
            Transform.translate(
              offset: const Offset(30, 140),
              child: Transform.rotate(
                angle: 0.08,
                child: _floatingBook('https://m.media-amazon.com/images/I/71oXb+-cT1L._AC_UF1000,1000_QL80_.jpg', opacity: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _floatingBook(String url, {double opacity = 1.0, bool isFront = false}) {
    return Container(
      width: 130,
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: isFront ? [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 15, offset: const Offset(0, 10))] : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: ColorFiltered(
          colorFilter: ColorFilter.mode(Colors.black.withOpacity(1.0 - opacity), BlendMode.darken),
          child: Image.network(url, fit: BoxFit.cover, cacheWidth: 200),
        ),
      ),
    );
  }

  // Lista de resultados de búsqueda
  Widget _buildSearchResults() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      itemCount: _mockResults.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          // Botón para input manual
          return GestureDetector(
            onTap: () async {
              final newBook = await Navigator.push<Book>(context, MaterialPageRoute(builder: (_) => const ManualBookFormScreen()));
              if (newBook != null && mounted) Navigator.pop(context, newBook); // Retornar hasta el home
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2E35),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFF3B5B84), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                  const SizedBox(width: 15),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Don\'t have the book you are looking for?', style: TextStyle(color: Colors.white54, fontSize: 13)),
                        SizedBox(height: 5),
                        Text('Input yourself', style: TextStyle(color: Colors.white, fontSize: 16)),
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        }

        final result = _mockResults[index - 1];
        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          decoration: BoxDecoration(
            color: const Color(0xFF23262D),
            borderRadius: BorderRadius.circular(15),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(result['cover'], width: 60, height: 90, fit: BoxFit.cover, cacheWidth: 150),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(result['title'], style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 5),
                            Text(result['author'], style: const TextStyle(color: Colors.white54, fontSize: 14), maxLines: 2),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                // Franja azul para libros que ya están en la biblioteca
                if (result['inLibrary'])
                  Positioned(
                    bottom: -15, right: -25,
                    child: Transform.rotate(
                      angle: -pi / 4,
                      child: Container(color: Colors.blue[400], width: 80, height: 25),
                    ),
                  )
              ],
            ),
          ),
        );
      },
    );
  }
}

// =====================================================================
// PANTALLA 2: FORMULARIO MANUAL COMPLETO (ESTILO DARK)
// =====================================================================
class ManualBookFormScreen extends StatefulWidget {
  const ManualBookFormScreen({super.key});

  @override
  State<ManualBookFormScreen> createState() => _ManualBookFormScreenState();
}

class _ManualBookFormScreenState extends State<ManualBookFormScreen> {
  final _titleCtrl = TextEditingController();
  final _pagesCtrl = TextEditingController();
  
  void _saveBook() {
    if (_titleCtrl.text.trim().isEmpty) return; // Validación básica

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newBook = Book(
      id: timestamp.toString(),
      title: _titleCtrl.text.trim(),
      author: 'Unknown Author', // Aquí se enlazaría con la lista de autores
      portadaUrl: 'https://picsum.photos/seed/$timestamp/200/300', // Placeholder
      paginasTotales: int.tryParse(_pagesCtrl.text) ?? 0,
      estado: BookState.pendiente,
    );

    Navigator.pop(context, newBook);
  }

  // Helpers para la UI
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, top: 25, bottom: 10),
      child: Text(title, style: const TextStyle(color: Colors.white54, fontSize: 14)),
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF23262D),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildTextField(String label, {TextEditingController? controller, String? hint, TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          TextField(
            controller: controller,
            keyboardType: type,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white24),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }

  Widget _buildCreatorRow(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 16)),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: Color(0xFF3B5B84), shape: BoxShape.circle),
            child: const Icon(Icons.add, color: Colors.white, size: 20),
          )
        ],
      ),
    );
  }

  Widget _buildSelectableRow(String label, String value, {bool isMenu = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white54, fontSize: 14)),
              if (isMenu) const Icon(Icons.unfold_more, color: Colors.white54, size: 18),
            ],
          ),
          const SizedBox(height: 5),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildActionRow(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 20),
          const SizedBox(width: 15),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 16)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF13151A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white54),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 15, top: 8, bottom: 8),
            child: ElevatedButton.icon(
              onPressed: _saveBook,
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Save'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B5B84),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Text('Add a book', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w500)),
            ),
            
            // Selector de Imagen Central
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 20),
                width: 130, height: 190,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2E35),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image, color: Colors.white24, size: 40),
                    SizedBox(height: 10),
                    Icon(Icons.camera_alt, color: Colors.white54, size: 20),
                  ],
                ),
              ),
            ),

            // Basic Info
            _buildSectionTitle('Basic info'),
            _buildSectionCard(children: [
              _buildTextField('Title', controller: _titleCtrl, hint: 'e.g. Harry Potter'),
              const Divider(color: Colors.white10, height: 1),
              _buildTextField('ISBN'),
              const Divider(color: Colors.white10, height: 1),
              _buildTextField('Total pages', controller: _pagesCtrl, type: TextInputType.number),
              const Divider(color: Colors.white10, height: 1),
              _buildTextField('Language', hint: 'English'),
            ]),

            // Creators Info
            _buildSectionTitle('Creators info'),
            _buildSectionCard(children: [
              _buildCreatorRow('Authors'),
              const Divider(color: Colors.white10, height: 1),
              _buildCreatorRow('Translators'),
              const Divider(color: Colors.white10, height: 1),
              _buildCreatorRow('Illustrators'),
              const Divider(color: Colors.white10, height: 1),
              _buildCreatorRow('Narrators'),
            ]),

            // Publication info
            _buildSectionTitle('Publication info'),
            _buildSectionCard(children: [
              _buildTextField('Publisher'),
              const Divider(color: Colors.white10, height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Publication date', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Year', style: TextStyle(color: Colors.white54, fontSize: 14)), Container(height: 30, color: const Color(0xFF1E2126), margin: const EdgeInsets.only(top: 5))])),
                        const SizedBox(width: 15),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Month', style: TextStyle(color: Colors.white54, fontSize: 14)), Container(height: 30, color: const Color(0xFF1E2126), margin: const EdgeInsets.only(top: 5))])),
                        const SizedBox(width: 15),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Day', style: TextStyle(color: Colors.white54, fontSize: 14)), Container(height: 30, color: const Color(0xFF1E2126), margin: const EdgeInsets.only(top: 5))])),
                      ],
                    )
                  ],
                ),
              )
            ]),

            // Type info
            _buildSectionTitle('Type info'),
            _buildSectionCard(children: [
              _buildSelectableRow('What type of book do you read?', 'E-book', isMenu: true),
              const Divider(color: Colors.white10, height: 1),
              _buildSelectableRow('How would you like to record your progress?', 'Page', isMenu: true),
            ]),

            // Description
            _buildSectionTitle('Description'),
            _buildSectionCard(children: [
              const SizedBox(height: 100), // Placeholder para textarea grande
            ]),

            // Series info
            _buildSectionTitle('Series info'),
            _buildSectionCard(children: [
              _buildSelectableRow('Is this part of a series?', 'No', isMenu: true),
            ]),

            // Classification info
            _buildSectionTitle('Classification info'),
            _buildSectionCard(children: [
              _buildSelectableRow('Do you want to add it to your wishlist?', 'No', isMenu: true),
              const Divider(color: Colors.white10, height: 1),
              _buildActionRow(Icons.folder_open, 'Select collections'),
              const Divider(color: Colors.white10, height: 1),
              _buildActionRow(Icons.local_offer_outlined, 'Add tags'),
            ]),

            // Status info
            _buildSectionTitle('Status info'),
            _buildSectionCard(children: [
              _buildSelectableRow('Status', 'To read', isMenu: true),
            ]),

            const SizedBox(height: 25),
            
            // Extras
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Purchase logs', style: TextStyle(color: Colors.white54, fontSize: 16)),
                  Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Color(0xFF23262D), shape: BoxShape.circle), child: const Icon(Icons.add, color: Colors.white70, size: 20)),
                ],
              ),
            ),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 24), child: Divider(color: Colors.white10, height: 30)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Loan records', style: TextStyle(color: Colors.white54, fontSize: 16)),
                  Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Color(0xFF23262D), shape: BoxShape.circle), child: const Icon(Icons.add, color: Colors.white70, size: 20)),
                ],
              ),
            ),

            const SizedBox(height: 50), // Espacio final
          ],
        ),
      ),
    );
  }
}