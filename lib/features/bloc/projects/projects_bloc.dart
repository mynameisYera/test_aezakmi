import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../service/services.dart';
import 'projects_event.dart';
import 'projects_state.dart';

class ProjectsBloc extends Bloc<ProjectsEvent, ProjectsState> {
  ProjectsBloc({
    required PaintServices services,
    required FirebaseAuth auth,
  })  : _services = services,
        _auth = auth,
        super(const ProjectsInitial()) {
    on<LoadProjectImage>(_onLoadProjectImage);
    on<SaveProjectImage>(_onSaveProjectImage);
  }

  final PaintServices _services;
  final FirebaseAuth _auth;

  Future<void> _onLoadProjectImage(
    LoadProjectImage event,
    Emitter<ProjectsState> emit,
  ) async {
    emit(const ProjectsLoading());
    try {
      final bytes = await _services.downloadImageBytes(event.imageUrl);
      if (bytes == null) {
        throw Exception('ошибка');
      }
      emit(
        ProjectsImageLoaded(bytes: bytes, projectId: event.projectId),
      );
    } catch (error) {
      emit(ProjectsFailure(_mapError(error)));
    }
  }

  Future<void> _onSaveProjectImage(
    SaveProjectImage event,
    Emitter<ProjectsState> emit,
  ) async {
    emit(const ProjectsLoading());
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('Пользователь не авторизован');
      }
      final imageUrl = await _services.uploadImage(event.bytes);
      final projectId = await _services.saveProject(
        userId: userId,
        imageUrl: imageUrl,
        projectId: event.projectId,
      );
      emit(ProjectsSaved(projectId: projectId));
    } catch (error) {
      emit(ProjectsFailure(_mapError(error)));
    }
  }

  String _mapError(Object error) {
    return error.toString();
  }
}
