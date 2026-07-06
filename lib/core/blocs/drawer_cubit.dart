import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';

class DrawerCubit extends Cubit<TableEntity?> {
  DrawerCubit() : super(null);

  void openDrawer(TableEntity table) => emit(table);
  void closeDrawer() => emit(null);
}