import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Car Showcase',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.red,
      ),
      home: const CarShowcase(),
    );
  }
}

class CarShowcase extends StatefulWidget {
  const CarShowcase({super.key});

  @override
  State<CarShowcase> createState() => _CarShowcaseState();
}

class _CarShowcaseState extends State<CarShowcase> {
  final PageController _controller = PageController();
  Timer? _timer;
  int currentPage = 0;

  final List<Map<String, String>> cars = [
    {
      "brand": "Lamborghini",
      "image": "assets/lamborghini-aventador-rain.jpg",
      "info": "3,400 unidades",
      "speed": "350 km/h",
      "acceleration": "2.8 s",
    },
    {
      "brand": "Dodge",
      "image": "assets/front-view-black-sedan-sport-car-bridge.jpg",
      "info": "2,100 unidades",
      "speed": "327 km/h",
      "acceleration": "3.4 s",
    },
    {
      "brand": "Ferrari",
      "image": "assets/rainbow-end-road-landscape.jpg",
      "info": "9,800 unidades",
      "speed": "340 km/h",
      "acceleration": "2.9 s",
    },
    {
      "brand": "McLaren",
      "image": "assets/sunset-supercar.jpg",
      "info": "1,450 unidades",
      "speed": "341 km/h",
      "acceleration": "2.8 s",
    },
  ];

  @override
  void initState() {
    super.initState();

    // Precarga de imágenes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (var car in cars) {
        precacheImage(AssetImage(car["image"]!), context);
      }
    });

    // Auto scroll cada 5 segundos
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_controller.hasClients) {
        final nextPage = (currentPage + 1) % cars.length;
        _controller.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          /// 🚗 FONDO: PageView de imágenes
          PageView.builder(
            controller: _controller,
            itemCount: cars.length,
            onPageChanged: (index) {
              setState(() {
                currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(cars[index]["image"]!),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),

          /// 🌑 GRADIENTE: Overlay para legibilidad
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.8),
                  Colors.transparent,
                  Colors.transparent,
                  Colors.black.withOpacity(0.9),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.3, 0.7, 1.0],
              ),
            ),
          ),

          /// 🏷️ TEXTO INFORMATIVO
          Positioned(
            bottom: 140,
            left: 25,
            right: 25,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: Text(
                    cars[currentPage]["brand"]!.toUpperCase(),
                    key: ValueKey(currentPage),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Velocidad máxima: ${cars[currentPage]["speed"]}",
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                Text(
                  "0-100 km/h: ${cars[currentPage]["acceleration"]}",
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
          ),

          /// 🔘 BOTONES DE ACCIÓN
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text("DETALLES", 
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white, width: 1),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      cars[currentPage]["info"]!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// ⬅️➡️ CONTROLES DE NAVEGACIÓN
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _navButton(Icons.arrow_back_ios_new, () {
                    _controller.previousPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOut,
                    );
                  }),
                  _navButton(Icons.arrow_forward_ios, () {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOut,
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navButton(IconData icon, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, color: Colors.white.withOpacity(0.5), size: 30),
      onPressed: onPressed,
    );
  }
}