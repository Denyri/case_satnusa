import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../providers/post_provider.dart';
import '../widgets/states/shimmer_loading.dart';
import '../widgets/states/empty_state.dart';
import '../widgets/cards/post_card.dart';
import '../widgets/forms/post_form_sheet.dart';
import '../widgets/headers/post_header.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/feedback_utils.dart';
import '../widgets/errors/network_error_state.dart';

class DetailPage extends StatefulWidget {
  final UserModel user;

  const DetailPage({
    super.key,
    required this.user,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostProvider>().fetchPosts(widget.user.id);
    });
  }

  void showFormSheet({PostModel? post}) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: AppColors.primary, width: 2),
          ),
          child: SingleChildScrollView(
            child: PostFormSheet(
              initialPost: post,
              onSubmit: (title, body) async {
                final provider = context.read<PostProvider>();
                if (post == null) {
                  final newPost = PostModel(
                    userId: widget.user.id,
                    id: 0,
                    title: title,
                    body: body,
                  );
                  try {
                    await provider.addPost(newPost);
                    if (mounted) {
                      Navigator.pop(dialogContext);
                      FeedbackUtils.showSuccess(context, "Post berhasil ditambahkan");
                    }
                  } catch (e) {
                    if (mounted) {
                      FeedbackUtils.showError(context, e.toString());
                    }
                  }
                } else {
                  final updatedPost = PostModel(
                    userId: post.userId,
                    id: post.id,
                    title: title,
                    body: body,
                  );
                  try {
                    await provider.updatePost(updatedPost);
                    if (mounted) {
                      Navigator.pop(dialogContext);
                      FeedbackUtils.showSuccess(context, "Post berhasil diupdate");
                    }
                  } catch (e) {
                    if (mounted) {
                      FeedbackUtils.showError(context, e.toString());
                    }
                  }
                }
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> deletePost(PostModel post) async {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.primary)),
          title: const Text('HAPUS POSTINGAN', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.errorRed)),
          content: const Text('Apakah Anda yakin ingin menghapus postingan ini? Tindakan ini tidak dapat dibatalkan.', style: TextStyle(color: AppColors.textLight)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorRed,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                Navigator.pop(dialogContext); // Close dialog
                try {
                  await context.read<PostProvider>().deletePost(post.id);
                  if (mounted) {
                    FeedbackUtils.showSuccess(context, "Post berhasil dihapus");
                  }
                } catch (e) {
                  if (mounted) {
                    FeedbackUtils.showError(context, e.toString());
                  }
                }
              },
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Consumer<PostProvider>(
              builder: (context, provider, child) {
                return PostHeader(
                  user: widget.user,
                  postCount: provider.posts.length,
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: AppColors.textDark, size: 18),
                    label: const Text("KEMBALI", style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentAmber,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => showFormSheet(),
                    icon: const Icon(Icons.add, color: AppColors.textDark, size: 18),
                    label: const Text("POST BARU", style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentNeon,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Consumer<PostProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const ShimmerLoading(itemCount: 6);
                  }
                  
                  if (provider.errorMessage != null) {
                    return NetworkErrorState(
                      message: provider.errorMessage!,
                      onRetry: () {
                        context.read<PostProvider>().fetchPosts(widget.user.id);
                      },
                    );
                  }

                  final posts = provider.posts;
                  if (posts.isEmpty) {
                    return const EmptyState(
                      title: 'TIDAK ADA POSTINGAN',
                      message: 'User ini belum memiliki postingan apapun.',
                      icon: Icons.speaker_notes_off,
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: posts.length,
                    itemBuilder: (context, index) {
                      final post = posts[index];
                      return PostCard(
                        post: post,
                        onEdit: () => showFormSheet(post: post),
                        onDelete: () => deletePost(post),
                      );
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
