import 'package:arimac_assignment/data/providers/posts_provider.dart';
import 'package:arimac_assignment/presentation/post_list_details_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

class PostListPage extends ConsumerWidget {
  const PostListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postState = ref.watch(postsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text('Post List'),
        actions: [
          IconButton(
            onPressed: () => ref.read(postsProvider.notifier).refresh(),
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: postState.when(
        error: (error, _) => ErrorView(
          retry: ref.read(postsProvider.notifier).refresh,
          errorMsg: error.toString(),
        ),
        loading: () => Center(child: CircularProgressIndicator()),
        data: (posts) => ListView.separated(
          itemBuilder: (context, index) {
            final post = posts[index];
            return ListTile(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PostListDetailsPage(id: post.id),
                ),
              ),
              leading: CircleAvatar(child: Text(post.id.toString())),
              title: Text(post.title),
              trailing: Icon(Icons.arrow_forward_ios_rounded),
            );
          },
          separatorBuilder: (_, __) => const Divider(height: 2),
          itemCount: posts.length,
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final VoidCallback retry;
  final String errorMsg;
  const ErrorView({super.key, required this.retry, required this.errorMsg});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Text('Error', style: Theme.of(context).textTheme.titleMedium),
          Text(errorMsg, style: Theme.of(context).textTheme.titleSmall),
          IconButton(onPressed: retry, icon: Icon(Icons.refresh)),
        ],
      ),
    );
  }
}
