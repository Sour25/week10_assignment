import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../model/songs/song.dart';
import '../../dtos/song_dto.dart';
import 'song_repository.dart';

class SongRepositoryFirebase extends SongRepository {
  final Uri songsUri = Uri.https(
    'week9-practice-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/songs.json',
  );

  List<Song>? _cachedSongs;

  @override
  Future<List<Song>> fetchSongs({bool forceFetch = false}) async {
    if (!forceFetch && _cachedSongs != null) {
      return _cachedSongs!;
    }

    final http.Response response = await http.get(songsUri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data == null) return [];

      Map<String, dynamic> songJson = data;

      List<Song> result = [];
      for (final entry in songJson.entries) {
        result.add(SongDto.fromJson(entry.key, entry.value));
      }

      _cachedSongs = result;

      return result;
    } else {
      throw Exception('Failed to load songs');
    }
  }

  @override
  Future<Song?> fetchSongById(String id) async {
    return null;
  }

  @override
  Future<void> likeSong(String songId, int newLikes) async {
    final url = Uri.https(
      'week9-practice-default-rtdb.asia-southeast1.firebasedatabase.app',
      '/songs/$songId.json',
    );

    await http.patch(url, body: jsonEncode({'likes': newLikes}));
  }
}
