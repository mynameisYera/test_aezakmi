import 'dart:typed_data';

abstract class ProjectsState {
  const ProjectsState();
}

class ProjectsInitial extends ProjectsState {
  const ProjectsInitial();
}

class ProjectsLoading extends ProjectsState {
  const ProjectsLoading();
}

class ProjectsImageLoaded extends ProjectsState {
  const ProjectsImageLoaded({
    required this.bytes,
    required this.projectId,
  });

  final Uint8List bytes;
  final String projectId;
}

class ProjectsSaved extends ProjectsState {
  const ProjectsSaved({required this.projectId});

  final String projectId;
}

class ProjectsFailure extends ProjectsState {
  const ProjectsFailure(this.message);

  final String message;
}
