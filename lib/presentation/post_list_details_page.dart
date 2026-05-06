import 'package:arimac_assignment/data/models/post_model.dart';
import 'package:arimac_assignment/data/providers/posts_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

class PostListDetailsPage extends ConsumerStatefulWidget {
  final int id;
  const PostListDetailsPage({super.key, required this.id});

  @override
  ConsumerState<PostListDetailsPage> createState() =>
      _PostListDetailsPageState();
}

class _PostListDetailsPageState extends ConsumerState<PostListDetailsPage> {
  bool _isEditing = false;
  late TextEditingController _titleController;
  late TextEditingController _textBodyController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _textBodyController = TextEditingController();
  }

  @override
  void dispose() {
    super.dispose();
    _titleController.dispose();
    _textBodyController.dispose();
  }

  void _edit(PostModel post) {
    _titleController.text = post.title;
    _textBodyController.text = post.body;
    setState(() {
      _isEditing = true;
    });
  }

  void _cancel() {
    setState(() {
      _isEditing = false;
    });
  }

  void _save(PostModel post) {
    final newTitle = _titleController.text.trim();
    final newBody = _textBodyController.text.trim();

    final updatePost = post.copyWith(title: newTitle, body: newBody);
    ref.read(postsProvider.notifier).updatePost(updatePost);
    setState(() {
      _isEditing = false;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Updated')));
  }

  @override
  Widget build(BuildContext context) {
    final post = ref.watch(postByIdProvider(widget.id));

    if (post == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Post Details'),
        actions: _isEditing
            ? [
                TextButton(onPressed: _cancel, child: const Text('Cancel')),
                TextButton(
                  onPressed: () => _save(post),
                  child: const Text('Save'),
                ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: 'Edit post',
                  onPressed: () => _edit(post),
                ),
              ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: _isEditing
            ? EditView(
                titleController: _titleController,
                bodyTextController: _textBodyController,
              )
            : View(post: post),
      ),
    );
  }
}

class EditView extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController bodyTextController;

  const EditView({
    super.key,
    required this.titleController,
    required this.bodyTextController,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Title', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          TextField(
            controller: titleController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Enter title',
            ),
          ),
          SizedBox(height: 5),
          Text('Body', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          TextField(
            maxLines: 3,
            controller: bodyTextController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Enter body',
            ),
          ),
        ],
      ),
    );
  }
}

class View extends StatelessWidget {
  final PostModel post;
  const View({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(post.title, style: Theme.of(context).textTheme.titleLarge),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Divider(height: 2),
        ),
        Text(post.body, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
