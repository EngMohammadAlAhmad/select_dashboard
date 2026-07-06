import 'package:flutter/material.dart';

class UsersLoadingShimmer extends StatefulWidget {
  const UsersLoadingShimmer({super.key});

  @override
  State<UsersLoadingShimmer> createState() => _UsersLoadingShimmerState();
}

class _UsersLoadingShimmerState extends State<UsersLoadingShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        int crossAxisCount = 1;
        if (width > 1400) {
          crossAxisCount = 4;
        } else if (width > 1000) {
          crossAxisCount = 3;
        }
        else if (width > 600) {
          crossAxisCount = 2;
        }

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 1.5,
            crossAxisSpacing: 5.0,
            mainAxisSpacing: 5.0,
          ),
          itemCount: 8,
          itemBuilder: (context, index) {
            return AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return _ShimmerCard(
                  gradient: LinearGradient(
                    begin: .topLeft,
                    end: .bottomRight,
                    colors: [
                      Colors.grey[300]!,
                      Colors.grey[100]!,
                      Colors.grey[300]!,
                    ],
                    stops: [
                      _animation.value - 0.3,
                      _animation.value,
                      _animation.value + 0.3,
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  final Gradient gradient;

  const _ShimmerCard({required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(12.0),
        side: BorderSide(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const .all(20.0),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              children: [
                _buildShimmerBox(width: 48.0, height: 48.0, radius: 12.0),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      _buildShimmerBox(width: double.infinity, height: 16.0, radius: 4.0),
                      const SizedBox(height: 8.0),
                      _buildShimmerBox(width: 120.0, height: 12.0, radius: 4.0),
                    ],
                  ),
                ),
                const SizedBox(width: 8.0),
                _buildShimmerBox(width: 70.0, height: 24.0, radius: 12.0),
              ],
            ),
            const Spacer(),
            Divider(color: Colors.grey[200], height: 24.0),
            Row(
              children: [
                _buildShimmerBox(width: 80.0, height: 28.0, radius: 6.0),
                const Spacer(),
                _buildShimmerBox(width: 20.0, height: 20.0, radius: 4.0),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerBox({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: .circular(radius),
      ),
    );
  }
}