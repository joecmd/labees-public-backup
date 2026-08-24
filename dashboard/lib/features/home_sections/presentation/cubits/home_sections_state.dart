import 'package:labees_dashboard/features/home_sections/data/models/home_section_model.dart';

sealed class HomeSectionsState {
  const HomeSectionsState();
}

final class HomeSectionsInitial extends HomeSectionsState {
  const HomeSectionsInitial();
}

final class HomeSectionsLoading extends HomeSectionsState {
  const HomeSectionsLoading();
}

final class HomeSectionsSuccess extends HomeSectionsState {
  const HomeSectionsSuccess(this.entries);

  final List<HomeSectionModel> entries;
}

final class HomeSectionsError extends HomeSectionsState {
  const HomeSectionsError(this.message);

  final String message;
}

final class HomeSectionsSaving extends HomeSectionsState {
  const HomeSectionsSaving();
}

final class HomeSectionsSaved extends HomeSectionsState {
  const HomeSectionsSaved();
}

final class HomeSectionsSaveError extends HomeSectionsState {
  const HomeSectionsSaveError(this.message);

  final String message;
}
