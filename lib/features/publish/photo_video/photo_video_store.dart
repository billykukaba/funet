import 'package:flutter/foundation.dart';
import 'package:funet/features/publish/photo_video/photo_video_models.dart';

/// Store local des projets Photo→Vidéo.
class PhotoVideoStore extends ChangeNotifier {
  PhotoVideoStore._();
  static final PhotoVideoStore instance = PhotoVideoStore._();

  final Map<String, PhotoVideoProject> _byId = {};

  PhotoVideoProject? byId(String id) => _byId[id];

  void save(PhotoVideoProject project) {
    _byId[project.id] = project.copy();
    notifyListeners();
  }

  void remove(String id) {
    _byId.remove(id);
    notifyListeners();
  }
}
