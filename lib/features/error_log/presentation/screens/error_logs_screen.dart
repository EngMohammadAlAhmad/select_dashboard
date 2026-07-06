import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';
import 'package:select_dashboard/core/widgets/error_widget.dart';
import 'package:select_dashboard/features/error_log/domain/entities/error_log_entity.dart';
import 'package:select_dashboard/features/error_log/presentation/blocs/error_log_bloc.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';

class ErrorLogScreen extends StatefulWidget {
  const ErrorLogScreen({super.key});

  @override
  State<ErrorLogScreen> createState() => _ErrorLogScreenState();
}

class _ErrorLogScreenState extends State<ErrorLogScreen> {
  int _currentPage = 1;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? _currentRestaurantId;

  @override
  void initState() {
    super.initState();
    final restaurant = context.read<SelectedRestaurantCubit>().state;
    if (restaurant?.id != null) {
      _currentRestaurantId = restaurant!.id;
      _loadPage(1);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadPage(int pageNumber) {
    if (_currentRestaurantId == null) return;

    setState(() {
      _currentPage = pageNumber;
    });

    context.read<ErrorLogBloc>().add(
      GetErrorLogsEvent(
        pageNumber: pageNumber,
        restaurantId: _currentRestaurantId!,
      ),
    );
  }

  void _onRestaurantChanged(RestaurantEntity? restaurant) {
    if (restaurant?.id != null && restaurant!.id != _currentRestaurantId) {
      _currentRestaurantId = restaurant.id;
      setState(() {
        _currentPage = 1;
        _searchQuery = '';
        _searchController.clear();
      });
      _loadPage(1);
    }
  }

  List<ErrorLogEntity> _filterLogs(List<ErrorLogEntity> logs) {
    if (_searchQuery.isEmpty) {
      return logs;
    }

    return logs.where((log) {
      final traceId = log.traceId?.toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();
      return traceId.contains(query);
    }).toList();
  }

  Widget _buildHeaderCell(String text) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildDataCell(
      String text, {
        Color? color,
        Color? textColor,
        FontWeight? fontWeight,
        double? fontSize,
        String? fontFamily,
        int? maxLines,
        TextOverflow? overflow,
        bool isHighlighted = false,
        Color? backgroundColor,
        BoxBorder? border,
      }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? color,
        border: border,
        borderRadius: isHighlighted ? BorderRadius.circular(4) : null,
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontWeight: fontWeight,
          fontSize: fontSize,
          fontFamily: fontFamily,
        ),
        maxLines: maxLines,
        overflow: overflow,
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SelectedRestaurantCubit, RestaurantEntity?>(
      listener: (context, restaurant) => _onRestaurantChanged(restaurant),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'errorLogs'.tr(),
            style: Theme.of(context).textTheme.headlineLarge!.copyWith(color: Colors.white),
          ),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: BlocBuilder<ErrorLogBloc, BaseState<List<ErrorLogEntity>>>(
          builder: (context, state) {
            if (state.requestStatus == RequestStatus.loading && _currentPage == 1) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.requestStatus == RequestStatus.error) {
              return GeneralErrorWidget(
                message: '${'errorKeyword'.tr()}: ${state.message}',
                onRetry: () {
                  _loadPage(_currentPage);
                },
              );
            }

            final allErrorLogs = state.data ?? [];
            final filteredErrorLogs = _filterLogs(allErrorLogs);

            // Hide "No error logs found" if on the last page and no more logs
            if (allErrorLogs.isEmpty && _currentPage == 1) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 64,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'noResults'.tr(),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                // Search Bar
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _searchController,
                          hintText: 'searchByTraceId'.tr(),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                      ),
                      if (_searchQuery.isNotEmpty) ...[
                        const SizedBox(width: 12.0),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'results_count'.plural(
                              filteredErrorLogs.length,
                              args: [filteredErrorLogs.length.toString()],
                            ),
                            style: TextStyle(
                              color: Colors.blue.shade900,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Table Header and Content
                Expanded(
                  child: filteredErrorLogs.isEmpty && _currentPage == 1
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${'noLogsHint'.tr()}"$_searchQuery"',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                          child: Text('clearSearch'.tr()),
                        ),
                      ],
                    ),
                  )
                      : SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Table(
                          border: TableBorder.all(color: Colors.grey.shade300),
                          columnWidths: const {
                            0: FixedColumnWidth(60),
                            1: FixedColumnWidth(250),
                            2: FixedColumnWidth(80),
                            3: FixedColumnWidth(100),
                            4: FixedColumnWidth(300),
                            5: FixedColumnWidth(270),
                            6: FixedColumnWidth(130),
                          },
                          children: [
                            // Header Row
                            TableRow(
                              decoration: BoxDecoration(color: Colors.grey.shade200),
                              children: [
                                _buildHeaderCell('ID'),
                                _buildHeaderCell('Module'),
                                _buildHeaderCell('Action'),
                                _buildHeaderCell('Error Key'),
                                _buildHeaderCell('Error Message'),
                                _buildHeaderCell('Trace ID'),
                                _buildHeaderCell('Created At'),
                              ],
                            ),
                            // Data Rows
                            ...filteredErrorLogs.map((log) {
                              final bool isHighlighted = _searchQuery.isNotEmpty &&
                                  (log.traceId?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

                              return TableRow(
                                decoration: isHighlighted
                                    ? BoxDecoration(color: Colors.yellow.shade50)
                                    : null,
                                children: [
                                  _buildDataCell(log.id.toString()),
                                  _buildDataCell(
                                    log.module,
                                    color: Colors.blue.shade100,
                                    textColor: Colors.blue.shade900,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  _buildDataCell(log.action, fontWeight: FontWeight.w500),
                                  _buildDataCell(
                                    log.errorKey,
                                    color: Colors.red.shade50,
                                    textColor: Colors.red.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  _buildDataCell(
                                    log.errorMessage,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  _buildDataCell(
                                    log.traceId ?? 'N/A',
                                    isHighlighted: isHighlighted,
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                    fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
                                    textColor: isHighlighted ? Colors.orange.shade900 : null,
                                    backgroundColor: isHighlighted ? Colors.yellow.shade200 : null,
                                    border: isHighlighted
                                        ? Border.all(color: Colors.orange.shade700, width: 2)
                                        : null,
                                  ),
                                  _buildDataCell(_formatDateTime(log.createdAt), fontSize: 12),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Pagination Controls
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Previous Button
                      ElevatedButton.icon(
                        onPressed: _currentPage > 1 ? () => _loadPage(_currentPage - 1) : null,
                        icon: const Icon(Icons.chevron_left),
                        label: Text('previous'.tr()),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      // Current Page Indicator
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: state.requestStatus == RequestStatus.loading
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                            : Text(
                          '${'page'.tr()} $_currentPage',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      // Next Button
                      ElevatedButton.icon(
                        onPressed: !state.hasReachedMax! ? () => _loadPage(_currentPage + 1) : null,
                        icon: const Icon(Icons.chevron_right),
                        label: Text('next'.tr()),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          // Disable and gray out the button if hasReachedMax is true
                          backgroundColor: state.hasReachedMax!
                              ? Colors.grey.shade400
                              : Theme.of(context).primaryColor,
                          foregroundColor: state.hasReachedMax!
                              ? Colors.grey.shade700
                              : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _formatDateTime(String dateTimeStr) {
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} '
          '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeStr;
    }
  }
}