import 'dart:typed_data';

abstract class ProjectsEvent {
  const ProjectsEvent();
}

class LoadProjectImage extends ProjectsEvent {
  const LoadProjectImage({
    required this.projectId,
    required this.imageUrl,
  });

  final String projectId;
  final String imageUrl;
}

class SaveProjectImage extends ProjectsEvent {
  const SaveProjectImage({
    required this.bytes,
    this.projectId,
  });

  final Uint8List bytes;
  final String? projectId;
}
