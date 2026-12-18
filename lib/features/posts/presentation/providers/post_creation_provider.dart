import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/features/posts/data/models/post_item_model.dart';

class PostCreationProvider extends ChangeNotifier {
  final ImagePicker _picker = ImagePicker();

  // Selected media type: 'photo' or 'video'
  String _postType = 'photo'; // 'photo' or 'video'

  // Photo state
  final List<XFile> _selectedPhotos = [];
  String _photoCaption = '';
  String _altText = '';
  String _photoVisibility = 'Public';

  // Video state
  XFile? _selectedVideo;
  String _videoCaption = '';
  String _coverFrame = '0:04';
  String _videoVisibility = 'Public';

  // Published posts feed & drafts
  final List<PostItemModel> _feedPosts = [
    PostItemModel(
      id: 'default_photo_post',
      artistName: 'Anushka',
      artistUsername: '@anushka',
      artistAvatar: AppAssets.lanaDelRey,
      isVerified: true,
      timeAgo: '48m',
      mediaType: PostMediaType.photo,
      mediaPaths: [AppAssets.lanaDelRey],
      caption: "Still thinking about the lights at Luna Rae's Kathmandu show.\n\n#Kathmandu #LunaRae",
      altText: 'Artist performing live on stage under a giant glowing purple moon prop with concert lights.',
      visibility: 'Public',
      likesCount: 248,
      commentsCount: 18,
      sharesCount: 12,
      isLiked: false,
      isBookmarked: false,
      comments: [
        PostCommentModel(
          id: 'c1',
          username: 'Rhea',
          avatarUrl: AppAssets.sza,
          timeAgo: '20m',
          text: 'The colors were unreal in person.',
          likesCount: 5,
        ),
      ],
    ),
    PostItemModel(
      id: 'default_video_post',
      artistName: 'Luna Rae',
      artistUsername: '@lunarae',
      artistAvatar: AppAssets.lanaDelRey,
      isVerified: true,
      timeAgo: '2h',
      mediaType: PostMediaType.video,
      mediaPaths: ['assets/audio/sample_video.mp4'], // or fallback sample
      caption: "Kathmandu, you sang it louder than I did. Here's 24 seconds from the encore.\n\n#LiveMusic #LunaRae",
      coverFrame: '0:04',
      visibility: 'Public',
      likesCount: 1200,
      commentsCount: 38,
      sharesCount: 96,
      isLiked: true,
      isBookmarked: true,
      comments: [
        PostCommentModel(
          id: 'cv1',
          username: 'Rhea',
          avatarUrl: AppAssets.sza,
          timeAgo: '1h',
          text: 'That encore was unreal.',
          likesCount: 12,
        ),
      ],
    ),
  ];

  final List<PostItemModel> _drafts = [];

  bool _isPublishing = false;

  // Getters
  String get postType => _postType;
  List<XFile> get selectedPhotos => _selectedPhotos;
  String get photoCaption => _photoCaption;
  String get altText => _altText;
  String get photoVisibility => _photoVisibility;

  XFile? get selectedVideo => _selectedVideo;
  String get videoCaption => _videoCaption;
  String get coverFrame => _coverFrame;
  String get videoVisibility => _videoVisibility;

  List<PostItemModel> get feedPosts => _feedPosts;
  List<PostItemModel> get drafts => _drafts;
  bool get isPublishing => _isPublishing;

  // Setters
  void setPostType(String type) {
    if (_postType == type) return;
    _postType = type;
    notifyListeners();
  }

  void setPhotoCaption(String val) {
    _photoCaption = val;
    notifyListeners();
  }

  void setAltText(String val) {
    _altText = val;
    notifyListeners();
  }

  void setPhotoVisibility(String val) {
    _photoVisibility = val;
    notifyListeners();
  }

  void setVideoCaption(String val) {
    _videoCaption = val;
    notifyListeners();
  }

  void setCoverFrame(String val) {
    _coverFrame = val;
    notifyListeners();
  }

  void setVideoVisibility(String val) {
    _videoVisibility = val;
    notifyListeners();
  }

  // Media Pickers
  Future<void> pickPhotos({bool multiple = true}) async {
    try {
      if (multiple) {
        final List<XFile> images = await _picker.pickMultiImage();
        if (images.isNotEmpty) {
          _selectedPhotos.addAll(images);
          notifyListeners();
        }
      } else {
        final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          _selectedPhotos.add(image);
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error picking photo: $e');
      // Fallback sample image if platform picker fails or running in test environment
      _selectedPhotos.add(XFile(AppAssets.lanaDelRey));
      notifyListeners();
    }
  }

  void removePhoto(int index) {
    if (index >= 0 && index < _selectedPhotos.length) {
      _selectedPhotos.removeAt(index);
      notifyListeners();
    }
  }

  void replacePhoto(int index) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null && index >= 0 && index < _selectedPhotos.length) {
        _selectedPhotos[index] = image;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error replacing photo: $e');
    }
  }

  Future<void> pickVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        _selectedVideo = video;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error picking video: $e');
      // Fallback sample video path
      _selectedVideo = XFile('assets/audio/sample_video.mp4');
      notifyListeners();
    }
  }

  void removeVideo() {
    _selectedVideo = null;
    notifyListeners();
  }

  void replaceVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        _selectedVideo = video;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error replacing video: $e');
    }
  }

  // Save Draft
  void savePhotoDraft() {
    final draft = PostItemModel(
      id: 'draft_photo_${DateTime.now().millisecondsSinceEpoch}',
      artistName: 'Anushka',
      artistUsername: '@anushka',
      artistAvatar: AppAssets.lanaDelRey,
      isVerified: true,
      timeAgo: 'Draft',
      mediaType: PostMediaType.photo,
      mediaPaths: _selectedPhotos.isNotEmpty ? _selectedPhotos.map((e) => e.path).toList() : [AppAssets.lanaDelRey],
      caption: _photoCaption,
      altText: _altText,
      visibility: _photoVisibility,
      likesCount: 0,
      commentsCount: 0,
      sharesCount: 0,
      comments: [],
    );
    _drafts.add(draft);
    notifyListeners();
  }

  void saveVideoDraft() {
    final draft = PostItemModel(
      id: 'draft_video_${DateTime.now().millisecondsSinceEpoch}',
      artistName: 'Luna Rae',
      artistUsername: '@lunarae',
      artistAvatar: AppAssets.lanaDelRey,
      isVerified: true,
      timeAgo: 'Draft',
      mediaType: PostMediaType.video,
      mediaPaths: [_selectedVideo?.path ?? 'assets/audio/sample_video.mp4'],
      caption: _videoCaption,
      coverFrame: _coverFrame,
      visibility: _videoVisibility,
      likesCount: 0,
      commentsCount: 0,
      sharesCount: 0,
      comments: [],
    );
    _drafts.add(draft);
    notifyListeners();
  }

  // Publish Photo Post
  Future<PostItemModel> publishPhotoPost() async {
    _isPublishing = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    final post = PostItemModel(
      id: 'photo_post_${DateTime.now().millisecondsSinceEpoch}',
      artistName: 'Anushka',
      artistUsername: '@anushka',
      artistAvatar: AppAssets.lanaDelRey,
      isVerified: true,
      timeAgo: 'Just now',
      mediaType: PostMediaType.photo,
      mediaPaths: _selectedPhotos.isNotEmpty ? _selectedPhotos.map((e) => e.path).toList() : [AppAssets.lanaDelRey],
      caption: _photoCaption.isEmpty ? 'Kathmandu lights.' : _photoCaption,
      altText: _altText.isEmpty ? null : _altText,
      visibility: _photoVisibility,
      likesCount: 1,
      commentsCount: 0,
      sharesCount: 0,
      isLiked: true,
      comments: [],
    );

    _feedPosts.insert(0, post);
    _selectedPhotos.clear();
    _photoCaption = '';
    _altText = '';
    _isPublishing = false;
    notifyListeners();
    return post;
  }

  // Publish Video Post
  Future<PostItemModel> publishVideoPost() async {
    _isPublishing = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    final post = PostItemModel(
      id: 'video_post_${DateTime.now().millisecondsSinceEpoch}',
      artistName: 'Luna Rae',
      artistUsername: '@lunarae',
      artistAvatar: AppAssets.lanaDelRey,
      isVerified: true,
      timeAgo: 'Just now',
      mediaType: PostMediaType.video,
      mediaPaths: [_selectedVideo?.path ?? 'assets/audio/sample_video.mp4'],
      caption: _videoCaption.isEmpty ? "Kathmandu, you sang it louder!" : _videoCaption,
      coverFrame: _coverFrame,
      visibility: _videoVisibility,
      likesCount: 1,
      commentsCount: 0,
      sharesCount: 0,
      isLiked: true,
      comments: [],
    );

    _feedPosts.insert(0, post);
    _selectedVideo = null;
    _videoCaption = '';
    _isPublishing = false;
    notifyListeners();
    return post;
  }

  // Interactions on posts
  void toggleLike(PostItemModel post) {
    post.isLiked = !post.isLiked;
    post.likesCount += post.isLiked ? 1 : -1;
    notifyListeners();
  }

  void toggleBookmark(PostItemModel post) {
    post.isBookmarked = !post.isBookmarked;
    notifyListeners();
  }

  void addComment(PostItemModel post, String text) {
    if (text.trim().isEmpty) return;
    final comment = PostCommentModel(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      username: 'You',
      avatarUrl: AppAssets.lanaDelRey,
      timeAgo: 'Just now',
      text: text.trim(),
      likesCount: 0,
    );
    post.comments.insert(0, comment);
    post.commentsCount = post.comments.length;
    notifyListeners();
  }
}
