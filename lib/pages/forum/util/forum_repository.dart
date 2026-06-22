import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/model/tag.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForumRepository {
  final SupabaseClient supabase;

  ForumRepository(this.supabase);

  Future<List<Map<String, dynamic>>> fetchPosts(String? userId) async {
    try {
      debugPrint('📋 Repository.fetchPosts - userId: $userId');

      final query = supabase.from('posts').select('''
          *,
          post_tags(tag),
          responses!parent_post_id(
            *,
            child_count:responses!parent_response_id(id),
            count_response_votes,
            response_votes(user_id, vote_type)
          ),
          response_count: responses(count),
          count_post_votes,
          post_votes(user_id, vote_type)
        ''');

      final result = await query.order('created_at', ascending: false);

      debugPrint('📋 Repository.fetchPosts - Received ${result.length} posts');
      return result;
    } catch (e) {
      debugPrint('❌ Repository error fetching posts: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> voteOnPost(
    String postId,
    String userId,
    String? voteType,
  ) async {
    try {
      final response = await supabase.from('post_votes').upsert({
        'vote_type': voteType,
        'user_id': userId,
        'post_id': postId,
      }).select();

      return response.isNotEmpty ? response.first : {};
    } catch (e) {
      debugPrint('Repository error voting on post: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> voteOnResponse(
    String responseId,
    String userId,
    String? voteType,
  ) async {
    try {
      final response = await supabase.from('response_votes').upsert({
        'vote_type': voteType,
        'user_id': userId,
        'response_id': responseId,
      }).select();

      return response.isNotEmpty ? response.first : {};
    } catch (e) {
      debugPrint('Repository error voting on comment: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchNestedResponses(
    String parentResponseId,
  ) async {
    try {
      final response = await supabase
          .from('responses')
          .select('''
            *,
            child_count:responses!parent_response_id(id)
          ''')
          .eq('parent_response_id', parentResponseId)
          .order('created_at', ascending: true);

      return response;
    } catch (e) {
      debugPrint('Repository error fetching nested responses: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createPost({
    required String userId,
    required String content,
    required String title,
    List<Tag>? tags,
    Location? location,
  }) async {
    try {
      // Insert a new post into the 'posts' table
      final response = await supabase
          .from('posts')
          .insert({
            'title': title,
            'content': content,
            'user_id': userId,
            if (location != null) 'location': location.locode,
          })
          .select()
          .single();

      final postId = response['id'].toString();

      // If tags are provided, insert them into post_tags table
      if (tags != null && tags.isNotEmpty) {
        await supabase.from('post_tags').insert(
              tags
                  .map(
                    (tag) => {
                      'post_id': postId,
                      'tag': tag.tagID,
                    },
                  )
                  .toList(),
            );
      }

      return response;
    } catch (e) {
      debugPrint('Repository error creating post: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createResponse({
    required String content,
    required String userId,
    required String postId,
    String? parentResponseId,
  }) async {
    try {
      final newResponseData = {
        'content': content,
        'user_id': userId,
        'parent_post_id': postId,
        if (parentResponseId != null) 'parent_response_id': parentResponseId,
      };

      final newResponse = await supabase
          .from('responses')
          .insert(newResponseData)
          .select()
          .single();

      return newResponse;
    } catch (e) {
      debugPrint('Repository error creating response: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> updateResponse(
    String responseId,
    String content,
    String userId, {
    bool returnData = false,
  }) async {
    try {
      final updateData = {
        'content': content,
        'edited_at': DateTime.now().toUtc().toIso8601String(),
        'edited_by_user_id': userId,
      };

      if (returnData) {
        final response = await supabase
            .from('responses')
            .update(updateData)
            .eq('id', responseId)
            .select()
            .single();
        return response;
      } else {
        await supabase
            .from('responses')
            .update(updateData)
            .eq('id', responseId);
        return null;
      }
    } catch (e) {
      debugPrint('Repository error updating response: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updatePost({
    required String postId,
    required String content,
    required String userId,
  }) async {
    try {
      final updateData = {
        'content': content,
        'edited_at': DateTime.now().toUtc().toIso8601String(),
        'edited_by_user_id': userId,
      };

      final response = await supabase
          .from('posts')
          .update(updateData)
          .eq('id', postId)
          .select('''
        *,
        post_tags(tag),
        responses!parent_post_id(
          *,
          child_count:responses!parent_response_id(id)
        ),
        response_count: responses(count)
      ''').single();

      return response;
    } catch (e) {
      debugPrint('Repository error updating post: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchSinglePost(String postId) async {
    try {
      final response = await supabase.from('posts').select('''
        *,
        post_tags(tag),
        responses!parent_post_id(
          *,
          child_count:responses!parent_response_id(id),
          count_response_votes,
          response_votes(user_id, vote_type)
        ),
        response_count: responses(count),
        count_post_votes,
        post_votes(user_id, vote_type)
      ''').eq('id', postId).single();

      return response;
    } catch (e) {
      debugPrint('Repository error fetching single post: $e');
      rethrow;
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      await supabase.from('posts').delete().match({'id': postId});
    } catch (e) {
      debugPrint('Repository error deleting post: $e');
      rethrow;
    }
  }

  Future<void> deleteResponse(String responseId) async {
    try {
      await supabase.from('responses').delete().match({'id': responseId});
    } catch (e) {
      debugPrint('Repository error deleting response: $e');
      rethrow;
    }
  }
}
