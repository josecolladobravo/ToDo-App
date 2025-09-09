import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/dominio/tarea.dart';
import 'package:todo_app/widgets/tarea_widget.dart';

class TutorialScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const TutorialScreen({super.key, required this.onComplete});

  @override
  _TutorialScreenState createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _tutorialData = [
    {
      'title': 'Bienvenido a la App de Tareas',
      'description': 'Organiza tu día a día de forma sencilla y eficiente.',
      'image': 'assets/foto.png',
    },
    {
      'title': 'Crea tareas',
      'description': 'Crea tareas con facilidad. Añádele un nombre, márcalas como importante/urgente, añade notas, pon fecha de vencimiento o añade un recordatorio para tener una notificación push en el móvil.',
      'image': 'assets/1.png',
    },
    {
      'title': 'Desliza para completar o eliminar',
      'description': 'Desliza una tarea hacia la derecha para completarla o hacia la izquierda para eliminarla. También puedes deslizar en el menú el nombre de una lista para eliminarla o modificar su nombre.',
      'image': 'assets/WhatsApp Image 2025-05-07 at 13.03.41 (3).jpeg',
    },    {
      'title': 'Taski, tu asistente virtual',
      'description': 'Pide recomendaciones y consejos a Taski, tu asistente virtual para la gestión de tareas.',
      'image': 'assets/3.png',
    },
  ];

  @override
  void initState() {
    super.initState();

  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onSkip() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('tutorial_completed', true);
    widget.onComplete();
  }

  void _onComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('tutorial_completed', true);
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextButton(
                  onPressed: _onSkip,
                  child: Text(
                    'Omitir',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 16.0,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _tutorialData.length,
                onPageChanged: (int page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                itemBuilder: (context, index) {
                  return _buildPage(
                    title: _tutorialData[index]['title'] ?? '',
                    description: _tutorialData[index]['description'] ?? '',
                    imagePath: _tutorialData[index]['image'] ?? '',
                    videoPath: _tutorialData[index]['video'],
                    fallbackIcon: _tutorialData[index]['fallbackIcon'],
                    fallbackColor: _tutorialData[index]['fallbackColor'],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _buildPageIndicator(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    ElevatedButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeIn,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 15.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.0),
                        ),
                      ),
                      child: const Text('Atrás'),
                    )
                  else
                    const SizedBox(width: 100),
                  ElevatedButton(
                    onPressed: () {
                      if (_currentPage == _tutorialData.length - 1) {
                        _onComplete();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeIn,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 15.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.0),
                      ),
                    ),
                    child: Text(_currentPage == _tutorialData.length - 1 ? 'Comenzar' : 'Siguiente'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }  Widget _buildPage({
    required String title,
    required String description,
    required String imagePath,
    String? videoPath,
    IconData? fallbackIcon,
    Color? fallbackColor,
  }) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(_currentPage == 2 ? 15.0 : 20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildImage(imagePath, fallbackIcon, fallbackColor),
            
            SizedBox(height: _currentPage == 2 || _currentPage == 3 ? 1.0 : 20.0),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(
                fontSize: 16.0,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
           
            if (_currentPage == 2) const SizedBox(height: 20.0),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(String imagePath, IconData? fallbackIcon, Color? fallbackColor) {
    
    if (imagePath == 'assets/1.png') {
      return Column(
        children: [
          SizedBox(
            height: 300, 
            child: Row(
              children: [
                Expanded(
                  child: _buildSingleImage('assets/1.png', fallbackIcon, fallbackColor),
                ),
                const SizedBox(width: 10), 
                Expanded(
                  child: _buildSingleImage('assets/2.jpeg', fallbackIcon, fallbackColor),
                ),
              ],
            ),
          ),
        ],
      );
    }    
    else if (imagePath == 'assets/WhatsApp Image 2025-05-07 at 13.03.41 (3).jpeg') {
      return SizedBox(
        height: 350,
        child: _buildDemoTask(),
      );
    }    
    else if (imagePath == 'assets/3.png') {
      
      return _buildImageCarousel([
        'assets/3.png',
        'assets/4.jpeg',
        'assets/5.jpeg',
        'assets/6.jpeg',
      ]);
    }
    else {
      
      return SizedBox(
        height: 250, 
        width: double.infinity,
        child: _buildSingleImage(imagePath, fallbackIcon, fallbackColor),
      );
    }
  }
  
  Widget _buildSwipeAnimation() {
    return PageView(
      children: [
        Container(
          margin: const EdgeInsets.all(8),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Image.asset(
                  'assets/WhatsApp Image 2025-05-07 at 13.03.41 (3).jpeg',
                  fit: BoxFit.contain,
                ),
              ),
              const Positioned(
                left: 20,
                child: Icon(
                  Icons.arrow_back,
                  color: Colors.green,
                  size: 40,
                ),
              ),
              const Positioned(
                right: 20,
                child: Icon(
                  Icons.arrow_forward,
                  color: Colors.red,
                  size: 40,
                ),
              ),
              const Positioned(
                bottom: 20,
                child: Text(
                  "Desliza ← o → para completar o eliminar",
                  style: TextStyle(
                    backgroundColor: Colors.black54,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.all(8),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Image.asset(
                  'assets/WhatsApp Image 2025-05-07 at 13.03.41 (4).jpeg',
                  fit: BoxFit.contain,
                ),
              ),
              Positioned(
                bottom: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Tarea completada (desliza para más ejemplos)",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.all(8),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Image.asset(
                  'assets/WhatsApp Image 2025-05-07 at 13.03.41 (2).jpeg',
                  fit: BoxFit.contain,
                ),
              ),
              Positioned(
                bottom: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Tarea eliminada",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSingleImage(String imagePath, IconData? fallbackIcon, Color? fallbackColor) {
    return FutureBuilder(
      future: Future.delayed(Duration.zero, () async {
        try {
          await DefaultAssetBundle.of(context).load(imagePath);
          return true;
        } catch (e) {
          print('Error cargando imagen $imagePath: $e');
          return false;
        }
      }),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.data == true) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  print('Error mostrando imagen $imagePath: $error');
                  return _buildFallbackContainer(fallbackIcon, fallbackColor);
                },
              ),
            );
          } else {
            return _buildFallbackContainer(fallbackIcon, fallbackColor);
          }
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }

  Widget _buildFallbackContainer(IconData? fallbackIcon, Color? fallbackColor) {
    return Container(
      height: 180,
      width: 180,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Center(
        child: fallbackIcon != null
            ? Icon(
                fallbackIcon,
                size: 80,
                color: fallbackColor ?? Colors.grey,
              )
            : const Icon(
                Icons.image_not_supported,
                size: 80,
                color: Colors.grey,
              ),
      ),
    );
  }

  List<Widget> _buildPageIndicator() {
    List<Widget> indicators = [];
    for (int i = 0; i < _tutorialData.length; i++) {
      indicators.add(
        Container(
          width: 10.0,
          height: 10.0,
          margin: const EdgeInsets.symmetric(horizontal: 4.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentPage == i
                ? Theme.of(context).primaryColor
                : Colors.grey.withOpacity(0.4),
          ),
        ),
      );
    }
    return indicators;
  }  
  Widget _buildDemoTask() {
    String confirmacionMensaje = "";
    
    final Tarea tareaDemostracion = Tarea(
      nombre: "Tarea de ejemplo para tutorial",
      isImportant: true,
      isUrgent: true,
      fechaVencimiento: DateTime.now().add(const Duration(days: 1)),
      lista: "Tutorial",
      notas: "Desliza para ver cómo se completan o eliminan tareas",
    );

    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setInnerState) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: Text(
                "Desliza la tarea para probar:",
                style: TextStyle(
                  fontSize: 16, 
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor
                ),
              ),
            ),
            Container(
              width: 280, 
              height: 150, 
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: Stack(
                children: [                
                  TareaWidget(
                    tarea: tareaDemostracion,
                    onEdit: (_) {},
                    onDelete: (_) {
                      setState(() {});
                      setInnerState(() {
                        confirmacionMensaje = "Tarea borrada";
                        Future.delayed(const Duration(seconds: 2), () {
                          if (mounted) {
                            setInnerState(() {
                              confirmacionMensaje = "";
                            });
                          }
                        });
                      });
                    },
                    onComplete: (_) {
                      setState(() {});
                      setInnerState(() {
                        confirmacionMensaje = "Tarea completada";
                        Future.delayed(const Duration(seconds: 2), () {
                          if (mounted) {
                            setInnerState(() {
                              confirmacionMensaje = "";
                            });
                          }
                        });
                      });
                    },
                    showSnackBar: false, 
                  ),
                  
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () {
                        
                      },
                      behavior: HitTestBehavior.translucent, 
                    ),
                  ),
                ],
              ),
            ),
            
            Container(
              height: 40,
              margin: const EdgeInsets.only(top: 8.0),
              alignment: Alignment.center,
              child: confirmacionMensaje.isNotEmpty 
                ? Text(
                    confirmacionMensaje,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  )
                : const Text(
                    "👆 Desliza para probar 👆",
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey,
                    ),
                  ),
            ),
          ],
        );
      }
    );  }
  
  Widget _buildImageCarousel(List<String> imagePaths) {
    
    final carouselController = PageController();
    
    int carouselPage = 0;

    
    List<String> validImagePaths = [];
    
    
    return FutureBuilder<List<String>>(
      future: Future.wait(imagePaths.map((path) async {
        try {
          await DefaultAssetBundle.of(context).load(path);
          print('Imagen cargada correctamente: $path');
          return path;
        } catch (e) {
          print('Error cargando imagen $path: $e');
          return ''; 
        }
      })),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasData) {
          validImagePaths = snapshot.data!.where((path) => path.isNotEmpty).toList();
          
          if (validImagePaths.isEmpty) {
            return Center(
              child: Text(
                "No se pudieron cargar las imágenes",
                style: TextStyle(color: Colors.red[700]),
              ),
            );
          }
          
          return StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                height: 340,
                child: Column(
                  children: [
                    Expanded(
                      child: PageView.builder(
                        controller: carouselController,
                        itemCount: validImagePaths.length,
                        onPageChanged: (index) {
                          setState(() {
                            carouselPage = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12.0),
                              child: Image.asset(
                                validImagePaths[index],
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  print('Error al mostrar imagen ${validImagePaths[index]}: $error');
                                  return Container(
                                    color: Colors.grey[300],
                                    child: const Center(
                                      child: Icon(Icons.error, size: 50, color: Colors.red),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        validImagePaths.length,
                        (index) => Container(
                          width: 8.0,
                          height: 8.0,
                          margin: const EdgeInsets.symmetric(horizontal: 4.0),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: carouselPage == index 
                                ? Theme.of(context).primaryColor 
                                : Theme.of(context).primaryColor.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ),
                    if (validImagePaths.length > 1) const SizedBox(height: 5),
                    if (validImagePaths.length > 1)
                      Text(
                        "Desliza para ver más ejemplos (${carouselPage + 1}/${validImagePaths.length})",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              );
            }
          );
        }
        
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                "Error al cargar las imágenes",
                style: TextStyle(color: Colors.red[700]),
              ),
            ],
          ),
        );
      },
    );
  }
}
