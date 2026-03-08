// Este archivo prueba la UI de la aplicación `BookTrackerApp`.

// Import estándar para utilidades asíncronas (Streams, Futures, etc.).
import 'dart:async';
// Import para codificar/decodificar datos (aquí se usa base64 para imagen de prueba).
import 'dart:convert';
// Import para clases de red/IO (HttpClient, HttpHeaders, HttpStatus...)
import 'dart:io';
// Tipos de datos byte (Uint8List) para representar la imagen fake.
import 'dart:typed_data';

// Import de widgets Material (Card, Icons, etc.).
import 'package:flutter/material.dart';
// Herramientas de testing de Flutter (tester, expect, find, testWidgets...).
import 'package:flutter_test/flutter_test.dart';

// Importa la aplicación que vamos a montar en los tests.
import 'package:book_tracker_app/main.dart';

// Punto de entrada de los tests. Aquí definimos pruebas y configuraciones.
void main() {
	// setUpAll se ejecuta una vez antes de todos los tests.
	// Aquí reemplazamos el HttpClient real por uno "fake" para evitar
	// llamadas a Internet cuando se renderizan `Image.network`.
	setUpAll(() {
		HttpOverrides.global = _TestHttpOverrides();
	});

	// tearDownAll se ejecuta al final de todos los tests.
	// Restauramos el comportamiento HTTP por defecto.
	tearDownAll(() {
		HttpOverrides.global = null;
	});

	// ---------------------- TEST 1 ----------------------
	// Verifica que la pantalla principal renderice elementos básicos.
	testWidgets('Muestra la pantalla principal con la biblioteca', (
		WidgetTester tester,
	) async {
		// Monta la app completa en el entorno de pruebas.
		await tester.pumpWidget(const BookTrackerApp());

		// pump() fuerza un frame adicional para que todo termine de dibujarse.
		await tester.pump();

		// Verificaciones (expect): buscamos widgets por texto o por tipo.
		// `find.text('My Bookshelf')` busca un Text con ese contenido.
		expect(find.text('My Bookshelf'), findsOneWidget);

		// Revisamos que las pestañas existan: 'Todos', 'Leyendo', 'Terminados', 'Pendientes'.
		expect(find.text('Todos'), findsOneWidget);
		expect(find.text('Leyendo'), findsOneWidget);
		expect(find.text('Terminados'), findsOneWidget);
		expect(find.text('Pendientes'), findsOneWidget);

		// Validamos que títulos de algunos libros del mock estén en pantalla.
		expect(find.text('Sí, Si Es Contigo'), findsOneWidget);
		expect(find.text('El Principito'), findsOneWidget);

		// Buscamos al menos 2 tarjetas (`Card`) en la grilla. No asumimos viewport completo.
		expect(find.byType(Card), findsAtLeastNWidgets(2));
	});

	// ---------------------- TEST 2 ----------------------
	// Verifica que al tocar el FAB (+) se abra la pantalla para añadir un libro.
	testWidgets('El botón agregar abre la pantalla de formulario', (
		WidgetTester tester,
	) async {
		// Montamos la app.
		await tester.pumpWidget(const BookTrackerApp());

		// Simula un tap sobre el icono `Icons.add` (el FAB).
		await tester.tap(find.byIcon(Icons.add));

		// pumpAndSettle espera a que todas las animaciones/navegaciones terminen.
		await tester.pumpAndSettle();

		// Verificamos que la pantalla de añadir libro está presente.
		expect(find.text('Añadir Nuevo Libro'), findsOneWidget);
		expect(find.text('Guardar Libro'), findsOneWidget);
	});
}

// ------------------ Mock para HTTP (Image.network) ------------------
// Flutter tests no realizan peticiones HTTP reales por seguridad; cuando
// la app usa Image.network, debemos proporcionar un HttpClient falso que
// devuelva bytes de imagen válidos para que la imagen se resuelva sin error.

// Clase que reemplaza el HttpClient global para los tests.
class _TestHttpOverrides extends HttpOverrides {
	@override
	HttpClient createHttpClient(SecurityContext? context) {
		// Retornamos una implementación mínima de HttpClient.
		return _MockHttpClient();
	}
}

// Implementación mínima de HttpClient necesaria por NetworkImage.
class _MockHttpClient implements HttpClient {
	// `autoUncompress` es una propiedad que Flutter intenta setear en el cliente.
	@override
	bool autoUncompress = true;

	// Timeout de conexión (no usado en el test, pero parte de la API).
	@override
	Duration? connectionTimeout;

	// userAgent (opcional). Lo dejamos como nulo por defecto.
	@override
	String? userAgent;

	// Cuando el framework solicita abrir una URL por GET, devolvemos un request fake.
	@override
	Future<HttpClientRequest> getUrl(Uri url) async {
		return _MockHttpClientRequest();
	}

	// openUrl también puede llamarse; devolvemos el mismo comportamiento.
	@override
	Future<HttpClientRequest> openUrl(String method, Uri url) async {
		return _MockHttpClientRequest();
	}

	// noSuchMethod permite que otros métodos de la interfaz no implementados
	// no rompan el test; delegamos al comportamiento por defecto.
	@override
	dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Implementación mínima de HttpClientRequest.
class _MockHttpClientRequest implements HttpClientRequest {
	// close() devuelve una respuesta fake (_MockHttpClientResponse).
	@override
	Future<HttpClientResponse> close() async {
		return _MockHttpClientResponse();
	}

	@override
	dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Respuesta fake que implementa HttpClientResponse y es un Stream de bytes.
class _MockHttpClientResponse extends Stream<List<int>>
		implements HttpClientResponse {
	// Bytes de una imagen PNG 1x1 en base64 (imagen mínima válida).
	static final Uint8List _imageBytes = base64Decode(
		'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAoMBgA9nY3sAAAAASUVORK5CYII=',
	);

	// Código de estado HTTP (200 OK) que devolveremos.
	@override
	int get statusCode => HttpStatus.ok;

	// Longitud del contenido (cantidad de bytes de la imagen).
	@override
	int get contentLength => _imageBytes.length;

	@override
	bool get isRedirect => false;

	@override
	HttpClientResponseCompressionState get compressionState =>
			HttpClientResponseCompressionState.notCompressed;

	// Información de conexión (no relevante en tests).
	@override
	HttpConnectionInfo? get connectionInfo => null;

	// Cabeceras HTTP; retornamos un objeto mínimo compatible.
	@override
	HttpHeaders get headers => _MockHttpHeaders();

	@override
	bool get persistentConnection => false;

	@override
	String get reasonPhrase => 'OK';

	@override
	X509Certificate? get certificate => null;

	// Cookies vacías.
	@override
	List<Cookie> get cookies => const [];

	// detachSocket no está implementado en este mock.
	@override
	Future<Socket> detachSocket() {
		throw UnimplementedError();
	}

	// redirect no es necesario para estos tests; lanzar si se invoca.
	@override
	Future<HttpClientResponse> redirect([
		String? method,
		Uri? url,
		bool? followLoops,
	]) {
		throw UnimplementedError();
	}

	// `listen` entrega los bytes de la imagen como un Stream, así Image.network
	// puede consumir los datos y construir un ImageProvider sin fallar.
	@override
	StreamSubscription<List<int>> listen(
		void Function(List<int> event)? onData, {
		Function? onError,
		void Function()? onDone,
		bool? cancelOnError,
	}) {
		return Stream<List<int>>.fromIterable(<List<int>>[_imageBytes]).listen(
			onData,
			onError: onError,
			onDone: onDone,
			cancelOnError: cancelOnError,
		);
	}

	@override
	dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Implementación mínima de HttpHeaders. `noSuchMethod` permite aceptar cualquier
// acceso no implementado sin romper el test.
class _MockHttpHeaders implements HttpHeaders {
	@override
	dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

