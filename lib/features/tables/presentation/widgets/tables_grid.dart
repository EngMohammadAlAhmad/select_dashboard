import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';
import 'package:select_dashboard/features/tables/presentation/widgets/table_card.dart';

class TablesGrid extends StatefulWidget {
  final List<TableEntity> tables;
  final void Function(TableEntity table)? onTableTap;
  final void Function(TableEntity table)? onAssignTable;
  final VoidCallback? onLoadMore;
  final bool isLoadingMore;
  final bool hasReachedMax;

  const TablesGrid({
    super.key,
    required this.tables,
    this.onTableTap,
    this.onAssignTable,
    this.onLoadMore,
    this.isLoadingMore = false,
    this.hasReachedMax = false,
  });

  @override
  State<TablesGrid> createState() => _TablesGridState();
}

class _TablesGridState extends State<TablesGrid> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom && !widget.isLoadingMore && !widget.hasReachedMax) {
      widget.onLoadMore?.call();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tables.isEmpty && !widget.isLoadingMore) {
      return Center(child: Text('noTables'.tr()));
    }

    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 1200
        ? 5
        : width > 900
        ? 4
        : width > 700
        ? 3
        : 2;

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: GridView.builder(
        controller: _scrollController,
        itemCount: widget.tables.length + (widget.isLoadingMore ? 1 : 0),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 12.0,
          crossAxisSpacing: 12.0,
        ),
        itemBuilder: (context, index) {
          if (index >= widget.tables.length) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            );
          }

          return TableCard(
            crossAxisCount: crossAxisCount,
            table: widget.tables[index],
            onTap: widget.onTableTap != null
                ? () => widget.onTableTap!(widget.tables[index])
                : null,
            onAssignTable: widget.onAssignTable != null
                ? () => widget.onAssignTable!(widget.tables[index])
                : null,
          );
        },
      ),
    );
  }
}