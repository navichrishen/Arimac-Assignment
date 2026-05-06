import 'dart:async';

import 'package:arimac_assignment/data/models/post_model.dart';
import 'package:arimac_assignment/data/repository/post_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// single instance of post repo
final postRepoProvider = Provider<PostRepo>((ref) {
  return PostRepo();
});

// future provider that executes the api to get posts
final getPostsData = FutureProvider<List<PostModel>>((ref) {
  final repo = ref.read(postRepoProvider);
  return repo.getPosts();
});

// async notifer build on the data fetched from api to manage or edit the data
class PostListNotifier extends AsyncNotifier<List<PostModel>> {
  @override
  FutureOr<List<PostModel>> build() {
    final repo = ref.read(postRepoProvider);
    return repo.getPosts();
  }

  // update method to update the post according to the id
  void updatePost(PostModel post) {
    state.whenData((current) {
      state = AsyncData(
        current.map((p) => p.id == post.id ? post : p).toList(),
      );
    });
  }

  // Future<void> refresh() async {
  //   final repo = ref.read(postRepoProvider);
  //   state = await AsyncValue.guard(() => repo.getPosts());
  // }

  // refresh fucntion to reload the data and tells the riverpod to load data
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(postRepoProvider);
      return repo.getPosts();
    });
  }
}

// links the state data to the ui
final postsProvider = AsyncNotifierProvider<PostListNotifier, List<PostModel>>(
  PostListNotifier.new,
);

// returns a post by id from the  post list and updates automatically
final postByIdProvider = Provider.family<PostModel?, int>((ref, id) {
  final postsAsync = ref.watch(postsProvider);

  final posts = postsAsync.value;
  if (posts == null) return null;

  return posts.firstWhere(
    (p) => p.id == id,
    orElse: () => throw StateError('Post $id not found'),
  );
});
