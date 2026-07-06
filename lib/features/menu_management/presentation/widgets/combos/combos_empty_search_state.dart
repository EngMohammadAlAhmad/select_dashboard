import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class CombosEmptySearchState extends StatelessWidget {
  const CombosEmptySearchState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80.0, color: Colors.grey.shade400),
          const SizedBox(height: 16.0),
          Text(
            'noResultsFound'.tr(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            'tryDifferentSearch'.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}