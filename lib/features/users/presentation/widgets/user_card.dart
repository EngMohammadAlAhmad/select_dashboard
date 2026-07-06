import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/features/users/domain/entities/user_entity.dart';

class UserCard extends StatelessWidget {
  final UserEntity user;

  const UserCard({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(12),
        side: BorderSide(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () {},
        borderRadius: .circular(12.0),
        child: Padding(
          padding: const .all(16.0),
          child: Column(
            mainAxisAlignment: .spaceBetween,
            crossAxisAlignment: .start,
            children: [
              Row(
                children: [
                  _buildAvatar(),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 16.0,
                            fontWeight: .w600,
                            color: Color(0xFF1F2937),
                          ),
                          maxLines: 1,
                          overflow: .ellipsis,
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          user.email,
                          style: TextStyle(
                            fontSize: 13.0,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: .ellipsis,
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(),
                ],
              ),
              const SizedBox(height: 12.0),
              Divider(
                color: Colors.grey[200],
                height: 1,
              ),
              const SizedBox(height: 8.0),
              Row(
                children: [
                  _buildRoleBadge(),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.more_vert, size: 20.0),
                    onPressed: () => _showOptionsMenu(context),
                    padding: .zero,
                    constraints: const BoxConstraints(),
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 40.0,
      height: 40.0,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: .topLeft,
          end: .bottomRight,
          colors: _getAvatarColors(),
        ),
        borderRadius: .circular(12.0),
      ),
      child: Center(
        child: Text(
          _getInitials(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18.0,
            fontWeight: .w600,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const .symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: user.isActive ? Colors.green[50] : Colors.grey[100],
        borderRadius: .circular(12.0),
        border: .all(
          color: user.isActive ? Colors.green[200]! : Colors.grey[300]!,
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Container(
            width: 6.0,
            height: 6.0,
            decoration: BoxDecoration(
              color: user.isActive ? Colors.green[600] : Colors.grey[400],
              shape: .circle,
            ),
          ),
          const SizedBox(width: 6.0),
          Text(
            user.isActive ? 'active'.tr() : 'inActive'.tr(),
            style: TextStyle(
              fontSize: 12.0,
              fontWeight: .w500,
              color: user.isActive ? Colors.green[700] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleBadge() {
    final roleConfig = _getRoleConfig();
    return Container(
      padding: const .symmetric(horizontal: 12.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: roleConfig['backgroundColor'],
        borderRadius: .circular(6.0),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(
            roleConfig['icon'] as IconData,
            size: 14.0,
            color: roleConfig['color'],
          ),
          const SizedBox(width: 6.0),
          Text(
            user.role,
            style: TextStyle(
              fontSize: 12.0,
              fontWeight: .w600,
              color: roleConfig['color'],
            ),
          ),
        ],
      ),
    );
  }

  String _getInitials() {
    final names = user.name.trim().split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return user.name.substring(0, 2).toUpperCase();
  }

  List<Color> _getAvatarColors() {
    final hash = user.name.hashCode;
    final colorSets = [
      [const Color(0xFF667EEA), const Color(0xFF764BA2)],
      [const Color(0xFFF093FB), const Color(0xFFF5576C)],
      [const Color(0xFF4FACFE), const Color(0xFF00F2FE)],
      [const Color(0xFF43E97B), const Color(0xFF38F9D7)],
      [const Color(0xFFFA709A), const Color(0xFFFEE140)],
      [const Color(0xFF30CFD0), const Color(0xFF330867)],
      [const Color(0xFFA8EDEA), const Color(0xFFFED6E3)],
      [const Color(0xFFFF9A9E), const Color(0xFFFECFEF)],
    ];
    return colorSets[hash.abs() % colorSets.length];
  }

  Map<String, dynamic> _getRoleConfig() {
    final role = user.role.toLowerCase();

    if (role.contains('admin')) {
      return {
        'color': const Color(0xFFDC2626),
        'backgroundColor': const Color(0xFFFEE2E2),
        'icon': Icons.shield,
      };
    } else if (role.contains('manager')) {
      return {
        'color': const Color(0xFFEA580C),
        'backgroundColor': const Color(0xFFFFEDD5),
        'icon': Icons.supervisor_account,
      };
    } else if (role.contains('waiter') || role.contains('server')) {
      return {
        'color': const Color(0xFF059669),
        'backgroundColor': const Color(0xFFD1FAE5),
        'icon': Icons.room_service,
      };
    } else if (role.contains('chef') || role.contains('cook')) {
      return {
        'color': const Color(0xFF7C3AED),
        'backgroundColor': const Color(0xFFEDE9FE),
        'icon': Icons.restaurant,
      };
    } else if (role.contains('cashier')) {
      return {
        'color': const Color(0xFF2563EB),
        'backgroundColor': const Color(0xFFDBEAFE),
        'icon': Icons.point_of_sale,
      };
    } else {
      return {
        'color': const Color(0xFF6B7280),
        'backgroundColor': const Color(0xFFF3F4F6),
        'icon': Icons.person,
      };
    }
  }

  void _showOptionsMenu(BuildContext context) {}
}