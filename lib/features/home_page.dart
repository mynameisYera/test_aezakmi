import 'package:aezakmi/core/gen/assets.dart';
import 'package:aezakmi/core/widget/app_button.dart';
import 'package:aezakmi/core/widget/app_colors.dart';
import 'package:aezakmi/core/widget/custom_appbar.dart';
import 'package:aezakmi/features/login_page.dart';
import 'package:aezakmi/features/paint_page.dart';
import 'package:aezakmi/features/service/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PaintServices _services = PaintServices();

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Галерея',
        onLeadingTap: () async {
          await FirebaseAuth.instance.signOut();
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => LoginPage()), (route) => false);
        },
      ),
      backgroundColor: Colors.red.withOpacity(0.0),
      body: Container(
        width: double.infinity,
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
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Expanded(
                    child: userId == null
                        ? const SizedBox.shrink()
                        : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                            stream: _services.projectsStream(userId),
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(
                                      'что-то пошло не так',
                                      style:
                                          const TextStyle(color: AppColors.white),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                );
                              }

                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }

                              final docs = snapshot.data?.docs ?? [];
                              if (docs.isEmpty) {
                                return const Center(
                                  child: Text(
                                    'Пока нет сохраненных проектов',
                                    style: TextStyle(color: AppColors.white),
                                  ),
                                );
                              }

                              return GridView.builder(
                                itemCount: docs.length,
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 1,
                                ),
                                itemBuilder: (context, index) {
                                  final data = docs[index].data();
                                  final imageUrl =
                                      data['imageUrl'] as String?;

                                  return GestureDetector(
                                    onTap: imageUrl == null
                                        ? null
                                        : () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => PaintPage(
                                                  projectId: docs[index].id,
                                                  initialImageUrl: imageUrl,
                                                ),
                                              ),
                                            );
                                          },
                                    child: Container(
                                      height: 160,
                                      decoration: BoxDecoration(
                                        color: AppColors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: imageUrl == null
                                          ? const Center(
                                              child: Text(
                                                'нет  изображения',
                                                style: TextStyle(
                                                  color: AppColors.white,
                                                ),
                                              ),
                                            )
                                          : Image.network(
                                              imageUrl,
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                  AppButton(
                    title: "Создать",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PaintPage(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}