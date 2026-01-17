import 'dart:typed_data';

import 'package:aezakmi/core/gen/assets.dart';
import 'package:aezakmi/core/widget/app_colors.dart';
import 'package:aezakmi/core/widget/color_picker_widget.dart';
import 'package:aezakmi/core/widget/custom_appbar.dart';
import 'package:aezakmi/core/widget/image_picker_widget.dart';
import 'package:aezakmi/core/widget/rounded_button.dart';
import 'package:aezakmi/core/getit/get_injection.dart';
import 'package:aezakmi/features/bloc/projects/projects_bloc.dart';
import 'package:aezakmi/features/bloc/projects/projects_event.dart';
import 'package:aezakmi/features/bloc/projects/projects_state.dart';
import 'package:aezakmi/features/home_page.dart';
import 'package:aezakmi/features/service/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_painter_v2/flutter_painter.dart';
import 'package:image_picker/image_picker.dart';

class PaintPage extends StatefulWidget {
  const PaintPage({
    super.key,
    this.projectId,
    this.initialImageUrl,
  });

  final String? projectId;
  final String? initialImageUrl;

  @override
  State<PaintPage> createState() => _PaintPageState();
}

class _PaintPageState extends State<PaintPage> {
  late final PainterController controller;
  late final ProjectsBloc _projectsBloc;
  Color selectedColor = AppColors.black;
  final PaintServices _services = getIt<PaintServices>();
  final GlobalKey _canvasKey = GlobalKey();
  Uint8List? _backgroundBytes;
  String? _projectId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    controller = PainterController()
      ..freeStyleMode = FreeStyleMode.draw
      ..freeStyleStrokeWidth = 4
      ..freeStyleColor = selectedColor;
    _projectsBloc = ProjectsBloc(
      services: getIt<PaintServices>(),
      auth: getIt<FirebaseAuth>(),
    );
    _projectId = widget.projectId;
    if (widget.initialImageUrl != null && _projectId != null) {
      _loadInitialImage(widget.initialImageUrl!);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    _projectsBloc.close();
    super.dispose();
  }

  Future<void> _loadInitialImage(String url) async {
    if (_projectId == null) {
      return;
    }
    _projectsBloc.add(
          LoadProjectImage(
            projectId: _projectId!,
            imageUrl: url,
          ),
        );
  }

  Future<void> _pickImage(ImageSource source) async {
    final bytes = await _services.pickImageBytes(source);
    if (bytes == null) {
      return;
    }

    setState(() => _backgroundBytes = bytes);
  }

  Future<void> _saveImage() async {
    final bytes = await _services.capturePng(_canvasKey);
    if (bytes == null) {
      return;
    }

    final saved = await _services.saveImageToGallery(bytes);

    saved ? Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => HomePage()), (route) => false) : null;
  }

  Future<void> _saveImageToFirebase() async {
    final bytes = await _services.capturePng(_canvasKey);
    if (bytes == null) {
      return;
    }
    _projectsBloc.add(
          SaveProjectImage(bytes: bytes, projectId: _projectId),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _projectsBloc,
      child: BlocListener<ProjectsBloc, ProjectsState>(
        listener: (context, state) {
          if (state is ProjectsLoading) {
            setState(() => _isSaving = true);
          }
          if (state is ProjectsImageLoaded) {
            setState(() {
              _backgroundBytes = state.bytes;
              _projectId = state.projectId;
              _isSaving = false;
            });
          }
          if (state is ProjectsSaved) {
            setState(() {
              _projectId = state.projectId;
              _isSaving = false;
            });
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
              (route) => false,
            );
          }
          if (state is ProjectsFailure) {
            setState(() => _isSaving = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Ошибка сохранения: ${state.message}')),
            );
          }
        },
        child: Scaffold(
          appBar: CustomAppBar(
            title: 'Новое изображение',
            leadingAsset: AppAssets.iconsArrowBack,
            leadingColor: AppColors.white,
            onLeadingTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => HomePage()),
                (route) => false,
              );
            },
            actionWidget: IconButton(
              onPressed: _isSaving ? null : _saveImageToFirebase,
              icon: Icon(
                Icons.done,
                color: _isSaving ? AppColors.grey : AppColors.white,
              ),
            ),
          ),
          backgroundColor: Colors.red.withOpacity(0.0),
          body: Stack(
            children: [
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AppAssets.imagesBackground),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: Image.asset(AppAssets.imagesPattern),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              RoundedButton(
                                icon: AppAssets.iconsDownload,
                                onTap: _saveImage,
                              ),
                              SizedBox(width: 12),
                              RoundedButton(
                                icon: AppAssets.iconsGallery,
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: ImagePickerWidget(
                                        onGalleryTap: () async {
                                          Navigator.pop(context);
                                          await _pickImage(ImageSource.gallery);
                                        },
                                        onCameraTap: () async {
                                          Navigator.pop(context);
                                          await _pickImage(ImageSource.camera);
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                              SizedBox(width: 12),
                              RoundedButton(
                                icon: AppAssets.iconsPen,
                                onTap: () {
                                  setState(() {
                                    controller.freeStyleMode =
                                        FreeStyleMode.draw;
                                    controller.freeStyleColor = selectedColor;
                                  });
                                },
                              ),
                              SizedBox(width: 12),
                              RoundedButton(
                                icon: AppAssets.iconsEraser,
                                onTap: () {
                                  setState(() {
                                    controller.freeStyleMode =
                                        FreeStyleMode.erase;
                                  });
                                },
                              ),
                              SizedBox(width: 12),
                              RoundedButton(
                                icon: AppAssets.iconsColors,
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: ColorPickerWidget(
                                        selectedColor: selectedColor,
                                        onColorSelected: (color) {
                                          setState(() {
                                            selectedColor = color;
                                            controller.freeStyleColor = color;
                                            controller.freeStyleMode =
                                                FreeStyleMode.draw;
                                          });
                                          Navigator.pop(context);
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          SizedBox(height: 24),
                          Container(
                            width: double.infinity,
                            height: 500,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: RepaintBoundary(
                              key: _canvasKey,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (_backgroundBytes != null)
                                    Image.memory(
                                      _backgroundBytes!,
                                      fit: BoxFit.cover,
                                    ),
                                  FlutterPainter(
                                    controller: controller,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 40),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              if (_isSaving)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.35),
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}