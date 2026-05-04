import 'package:flutter/material.dart';

import '../../../../core/auth/app_session.dart';
import '../../../../core/components/video_card.dart';
import '../../../../core/routing/app_route.dart';

/// Entrada de lista local hasta conectar con el backend.
typedef _HomeVideoRow = ({String title, String s3MediaUrl});

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<_HomeVideoRow> _mockVideos = [
    (
      title: 'Curso: primeros pasos en Flutter',
      s3MediaUrl: 'https://picsum.photos/seed/ytcopy1/1280/720',
    ),
    (
      title: 'Subido desde S3 (ejemplo de URL)',
      s3MediaUrl:
          'https://mi-canal-videos.s3.eu-west-1.amazonaws.com/thumbnails/intro.jpg',
    ),
    (
      title: 'Streaming desde bucket (mock)',
      s3MediaUrl:
          'https://cdn.ejemplo.com.s3.amazonaws.com/public/preview.webp',
    ),
    (
      title: 'Otro vídeo de demostración',
      s3MediaUrl: 'https://picsum.photos/seed/ytcopy2/1280/720',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final user = AppSession.user;
    final name = user?.name;
    final subtitle = name != null && name.isNotEmpty ? name : user?.email;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        actions: [
          TextButton(
            onPressed: () {
              AppSession.clear();
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoute.login.path,
                (_) => false,
              );
            },
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hola${subtitle != null ? ', $subtitle' : ''}',
                      style: theme.textTheme.headlineSmall,
                    ),
                    if (user != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${user.email} · id ${user.id}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      'Vídeos',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.separated(
                itemCount: _mockVideos.length,
                separatorBuilder: (_, __) => const SizedBox(height: 20),
                itemBuilder: (context, index) {
                  final row = _mockVideos[index];
                  return VideoCard(
                    title: row.title,
                    s3MediaUrl: row.s3MediaUrl,
                    onTap: () {
                      // Cuando conectes backend / reproductor, navega o abre URL firmada.
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
