import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

/// ========================
/// 1) MAIN APP
/// ========================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Course Grid Responsive',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const CourseGridPage(),
    );
  }
}

/// ========================
/// 2) DATA MODEL
/// ========================
class Course {
  final String id;
  final String title;
  final String level;
  final double price;
  final String imageUrl;

  Course({
    required this.id,
    required this.title,
    required this.level,
    required this.price,
    required this.imageUrl,
  });
}

/// ========================
/// 3) SAMPLE DATA
/// ========================
final List<Course> sampleCourses = [
  Course(
    id: '1',
    title: 'Flutter Basics',
    level: 'Beginner',
    price: 1990,
    imageUrl: 'https://via.placeholder.com/300x200?text=Flutter+Basics',
  ),
  Course(
    id: '2',
    title: 'Flutter Layouts',
    level: 'Beginner',
    price: 2490,
    imageUrl: 'https://via.placeholder.com/300x200?text=Flutter+Layouts',
  ),
  Course(
    id: '3',
    title: 'State Management',
    level: 'Intermediate',
    price: 2990,
    imageUrl: 'https://via.placeholder.com/300x200?text=State+Mgmt',
  ),
  Course(
    id: '4',
    title: 'Flutter Animations',
    level: 'Intermediate',
    price: 3290,
    imageUrl: 'https://via.placeholder.com/300x200?text=Animations',
  ),
  Course(
    id: '5',
    title: 'Clean Architecture',
    level: 'Advanced',
    price: 3990,
    imageUrl: 'https://via.placeholder.com/300x200?text=Architecture',
  ),
  Course(
    id: '6',
    title: 'Firebase Integration',
    level: 'Intermediate',
    price: 3590,
    imageUrl: 'https://via.placeholder.com/300x200?text=Firebase',
  ),
];

/// ========================
/// 4) MAIN PAGE (Stateful)
/// ========================
class CourseGridPage extends StatefulWidget {
  const CourseGridPage({super.key});

  @override
  State<CourseGridPage> createState() => _CourseGridPageState();
}

class _CourseGridPageState extends State<CourseGridPage> {
  Course? _selectedCourse;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth;

        final bool isNarrow = maxWidth < 600;
        final bool isMedium = maxWidth >= 600 && maxWidth < 900;
        final bool isWide = maxWidth >= 900;

        int crossAxisCount;
        if (isNarrow) {
          crossAxisCount = 1;
        } else if (isMedium) {
          crossAxisCount = 2;
        } else {
          crossAxisCount = 3;
        }

        final String subtitleText = isNarrow
            ? '(Mobile: 1 Column)'
            : isMedium
                ? '(Tablet: 2 Columns)'
                : '(Desktop/Wide: 3 Columns)';

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Responsive Course Grid'),
                Text(
                  subtitleText,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
            elevation: 2,
            shadowColor: Colors.black26,
          ),
          body: isWide && _selectedCourse != null
              ? _buildWideLayoutWithDetail()
              : _buildGridOnly(crossAxisCount),
        );
      },
    );
  }

  /// ============================
  /// GRID VIEW ONLY (จอแคบ/จอกลาง)
  /// ============================
  Widget _buildGridOnly(int crossAxisCount) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: sampleCourses.length,
      itemBuilder: (context, index) {
        final course = sampleCourses[index];
        return _CourseCard(
          course: course,
          onTap: () {
            setState(() {
              _selectedCourse = course;
            });

            // จอไม่กว้างมาก: ใช้ Dialog แสดง detail
            if (MediaQuery.of(context).size.width < 900) {
              _showCourseDetail(context, course);
            }
          },
        );
      },
    );
  }

  /// ===================================
  /// WIDE LAYOUT (Grid + Sidebar Detail)
  /// ===================================
  Widget _buildWideLayoutWithDetail() {
    return Row(
      children: [
        // Panel ซ้าย: Grid
        Expanded(
          flex: 3,
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: sampleCourses.length,
            itemBuilder: (context, index) {
              final course = sampleCourses[index];
              final bool isSelected = _selectedCourse?.id == course.id;

              return Stack(
                children: [
                  _CourseCard(
                    course: course,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        _selectedCourse = course;
                      });
                    },
                  ),
                  if (isSelected)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),

        const VerticalDivider(width: 1),

        // Panel ขวา: Detail
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: _CourseDetailPanel(course: _selectedCourse!),
          ),
        ),
      ],
    );
  }

  /// ===========================
  /// SHOW DETAIL DIALOG (จอแคบ)
  /// ===========================
  void _showCourseDetail(BuildContext context, Course course) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: _CourseDetailPanel(course: course),
          ),
        ),
      ),
    );
  }
}

/// ========================
/// 5) COURSE CARD WIDGET
/// ========================
class _CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onTap;
  final bool isSelected;

  const _CourseCard({
    required this.course,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: isSelected ? 8 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.grey[200],
                child: Image.network(
                  course.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported,
                          size: 48,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ),

            // INFO
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(
                      course.level,
                      style: const TextStyle(fontSize: 11),
                    ),
                    visualDensity: VisualDensity.compact,
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${course.price.toStringAsFixed(0)} THB',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 14,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ===========================
/// 6) COURSE DETAIL PANEL
/// ===========================
class _CourseDetailPanel extends StatelessWidget {
  final Course course;

  const _CourseDetailPanel({required this.course});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          course.title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),

        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            course.imageUrl,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: double.infinity,
                height: 200,
                color: Colors.grey[300],
                child: const Center(
                  child: Icon(Icons.image_not_supported, size: 48),
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return SizedBox(
                width: double.infinity,
                height: 200,
                child: Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Chip(
              label: Text(course.level),
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            ),
            const SizedBox(width: 12),
            Text(
              '${course.price.toStringAsFixed(0)} THB',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        Text(
          'Course Description',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),

        Text(
          'Lorem ipsum dolor sit amet. This is a detailed description of the course '
          '"${course.title}". \n\n'
          'Students will learn:\n'
          '• Fundamental concepts and best practices\n'
          '• Hands-on skills applicable to real-world projects\n'
          '• Level: ${course.level}\n\n'
          'Duration: 12 hours\n'
          'Includes: Video lectures, projects, and Q&A support.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('✅ Enrolled: ${course.title}'),
                  duration: const Duration(seconds: 2),
                  backgroundColor: Colors.green,
                ),
              );
            },
            icon: const Icon(Icons.check_circle),
            label: const Text('Enroll Now'),
          ),
        ),
      ],
    );
  }
}
