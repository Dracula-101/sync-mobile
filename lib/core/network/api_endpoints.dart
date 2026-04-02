class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String signup = '/auth/signup';
  static const String login = '/auth/login';
  static const String googleAuth = '/auth/google';
  static const String refreshToken = '/auth/refresh-token';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String logout = '/auth/logout';

  // User
  static const String me = '/user/me';
  static String userById(String userId) => '/user/$userId';
  static const String userSearch = '/user/search';
  static String followUser(String userId) => '/user/follow/$userId';
  static String unfollowUser(String userId) => '/user/unfollow/$userId';
  static String blockUser(String userId) => '/user/block/$userId';
  static String unblockUser(String userId) => '/user/unblock/$userId';
  static const String myOwnedCommunities = '/user/communities/owner';
  static const String myJoinedCommunities = '/user/communities/joined';

  // Post
  static const String createPost = '/post/create';
  static String editPost(String postId) => '/post/edit/$postId';
  static String getPost(String postId) => '/post/get/$postId';
  static const String getUserPosts = '/post/get/user';
  static String getCommunityPosts(String communityId) =>
      '/post/get/community/$communityId';
  static String likePost(String postId) => '/post/like/$postId';
  static String dislikePost(String postId) => '/post/dislike/$postId';
  static String savePost(String postId) => '/post/save/$postId';
  static String sharePost(String postId) => '/post/share/$postId';

  // Comment
  static const String createComment = '/comment/post/create';
  static String editComment(String commentId) =>
      '/comment/post/edit/$commentId';
  static String deleteComment(String commentId) =>
      '/comment/post/delete/$commentId';
  static String getPostComments(String postId) => '/comment/post/$postId';
  static const String createReply = '/comment/post/reply/create';
  static String editReply(String replyId) =>
      '/comment/post/reply/edit/$replyId';
  static String deleteReply(String replyId) =>
      '/comment/post/reply/delete/$replyId';
  static String getReplies(String postId, String commentId) =>
      '/comment/post/$postId/reply/$commentId';
  static String likeComment(String commentId) => '/comment/like/$commentId';
  static String dislikeComment(String commentId) =>
      '/comment/dislike/$commentId';
  static const String myComments = '/comment/user';
  static String userComments(String userId) => '/comment/user/$userId';

  // Community (Wavelength)
  static const String createCommunity = '/community/create';
  static String getCommunity(String communityId) =>
      '/community/$communityId';
  static const String searchCommunities = '/community/search';
  static const String autocompleteCommunities = '/community/autocomplete';
  static const String trendingCommunities = '/community/trending';
  static String joinCommunity(String communityId) =>
      '/community/user/join/$communityId';
  static String leaveCommunity(String communityId) =>
      '/community/user/leave/$communityId';
}
