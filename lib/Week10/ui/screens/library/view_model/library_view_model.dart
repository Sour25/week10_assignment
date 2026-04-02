import 'package:flutter/material.dart';

import '../../../../data/repositories/artist/artist_repository.dart';
import '../../../../data/repositories/songs/song_repository.dart';
import '../../../../model/artist/artist.dart';
import '../../../../model/songs/song.dart';
import '../../../states/player_state.dart';
import '../../../utils/async_value.dart';
import 'library_item_data.dart';

class LibraryViewModel extends ChangeNotifier {
  final SongRepository songRepository;
  final ArtistRepository artistRepository;
  final PlayerState playerState;

  AsyncValue<List<LibraryItemData>> data = AsyncValue.loading();

  LibraryViewModel({
    required this.songRepository,
    required this.artistRepository,
    required this.playerState,
  }) {
    playerState.addListener(notifyListeners);
    _init();
  }

  @override
  void dispose() {
    playerState.removeListener(notifyListeners);
    super.dispose();
  }

  void _init() async {
    fetchSong();
  }

  
  Future<void> fetchSong({bool forceFetch = false}) async {
    data = AsyncValue.loading();
    notifyListeners();

    try {
      List<Song> songs = await songRepository.fetchSongs(
        forceFetch: forceFetch,
      );

    List<Artist> artists = await artistRepository.fetchArtists();

      Map<String, Artist> mapArtist = {};
      for (Artist artist in artists) {
        mapArtist[artist.id] = artist;
      }

      List<LibraryItemData> result = songs
          .map(
            (song) =>
                LibraryItemData(song: song, artist: mapArtist[song.artistId]!),
          )
          .toList();

      data = AsyncValue.success(result);
    } catch (e) {
      data = AsyncValue.error(e);
    }

    notifyListeners();
  }


  Future<void> likeSong(LibraryItemData item) async {
    final song = item.song;
    final newLikes = song.likes + 1;

    try {
    
      song.likes = newLikes;
      notifyListeners();
      
      await songRepository.likeSong(song.id, newLikes);
    } catch (e) {
      print("Error liking song: $e");
    }
  }

  // PLAYER STATE METHODS
  bool isSongPlaying(Song song) => playerState.currentSong == song;

  void start(Song song) => playerState.start(song);

  void stop(Song song) => playerState.stop();
}
