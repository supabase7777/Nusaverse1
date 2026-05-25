import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ─── Shortcut akses Supabase client ───────────────────────────────────────────
final supabase = Supabase.instance.client;

// ─── SESSION ──────────────────────────────────────────────────────────────────
class AppSession {
  static bool loggedIn = false;
  static String? activeEmail;
  static String? activeUserId;
  static String? activeUserName;

  static Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    loggedIn = prefs.getBool('loggedIn') ?? false;
    activeEmail = prefs.getString('activeEmail');
    activeUserId = prefs.getString('activeUserId');
    activeUserName = prefs.getString('activeUserName');
  }

  static Future<void> login({
    required String email,
    required String userId,
    required String userName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    loggedIn = true;
    activeEmail = email;
    activeUserId = userId;
    activeUserName = userName;
    await prefs.setBool('loggedIn', true);
    await prefs.setString('activeEmail', email);
    await prefs.setString('activeUserId', userId);
    await prefs.setString('activeUserName', userName);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    loggedIn = false;
    activeEmail = null;
    activeUserId = null;
    activeUserName = null;
    await prefs.remove('loggedIn');
    await prefs.remove('activeEmail');
    await prefs.remove('activeUserId');
    await prefs.remove('activeUserName');

    // Reset AppData
    AppData.history.value = [];
    AppData.historyMeta.value = {};
    AppData.readSets.value = {};
    AppData.favorites.value = {};
  }
}

// ─── APP DATA (in-memory, diisi setelah login) ────────────────────────────────
class AppData {
  static final ValueNotifier<List<String>> history =
      ValueNotifier<List<String>>([]);
  // map: judul -> {episodes_read, total_episodes}
  static final ValueNotifier<Map<String, Map<String,int>>> historyMeta =
      ValueNotifier<Map<String, Map<String,int>>>({});
  // map: judul -> set episode numbers yang sudah dibaca
  static final ValueNotifier<Map<String, Set<int>>> readSets =
      ValueNotifier<Map<String, Set<int>>>({});

  static final ValueNotifier<Set<String>> favorites =
      ValueNotifier<Set<String>>({});
}

// ─── USER MODEL ───────────────────────────────────────────────────────────────
class User {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final String? birthDate;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.birthDate,
  });

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        photoUrl: map['photo_url'] as String?,
        birthDate: map['birth_date'] as String?,
      );
}

// ─── USER STORE (Supabase) ────────────────────────────────────────────────────
class UserStore {
  /// Login: cek email + password di tabel users
  /// Return null jika sukses, atau pesan error
  static Future<String?> login(String email, String password) async {
    try {
      final res = await supabase
          .from('users')
          .select()
          .eq('email', email.trim().toLowerCase())
          .maybeSingle();

      if (res == null) return 'email_not_found';
      if (res['password'] != password) return 'wrong_password';

      final uid = res['id'] as String;
      await AppSession.login(
        email: res['email'] as String,
        userId: uid,
        userName: res['name'] as String,
      );
      return null; // sukses
    } catch (e) {
      return 'Gagal login: $e';
    }
  }

  /// Register: simpan user baru ke Supabase
  /// Return null jika sukses, atau pesan error
  static Future<String?> register({
    required String name,
    required String email,
    required String password,
    String? birthDate,
  }) async {
    try {
      final existing = await supabase
          .from('users')
          .select('id')
          .eq('email', email.trim().toLowerCase())
          .maybeSingle();

      if (existing != null) return 'email_exists';

      final res = await supabase.from('users').insert({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'birth_date': birthDate,
      }).select().single();

      final uid = res['id'] as String;
      await AppSession.login(
        email: res['email'] as String,
        userId: uid,
        userName: res['name'] as String,
      );
      return null;
    } catch (e) {
      return 'Gagal daftar: $e';
    }
  }

  /// Ambil data user aktif
  static Future<User?> getActiveUser() async {
    final id = AppSession.activeUserId;
    if (id == null) return null;
    try {
      final res = await supabase
          .from('users')
          .select()
          .eq('id', id)
          .single();
      return User.fromMap(res);
    } catch (_) {
      return null;
    }
  }

  /// Update profil (nama, foto)
  static Future<String?> updateProfile({
    required String name,
    String? photoBase64,
  }) async {
    final id = AppSession.activeUserId;
    if (id == null) return 'Belum login';
    try {
      final updates = <String, dynamic>{'name': name.trim()};
      if (photoBase64 != null) updates['photo_url'] = photoBase64;

      await supabase.from('users').update(updates).eq('id', id);
      AppSession.activeUserName = name.trim();

      // update di SharedPreferences juga
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('activeUserName', name.trim());
      return null;
    } catch (e) {
      return 'Gagal update: $e';
    }
  }

  /// Update profil lengkap
  static Future<String?> updateProfileFull({
    required String name,
    required String email,
    required String password,
    String? photoBase64,
    String? birthDate,
  }) async {
    final id = AppSession.activeUserId;
    if (id == null) return 'Belum login';

    final trimEmail = email.trim().toLowerCase();
    final trimName = name.trim();

    if (trimName.isEmpty || trimEmail.isEmpty || password.isEmpty) {
      return 'Nama, Email, Password wajib diisi';
    }

    try {
      // cek email conflict (bukan milik sendiri)
      if (trimEmail != AppSession.activeEmail) {
        final existing = await supabase
            .from('users')
            .select('id')
            .eq('email', trimEmail)
            .maybeSingle();
        if (existing != null) return 'Email sudah digunakan';
      }

      final updates = <String, dynamic>{
        'name': trimName,
        'email': trimEmail,
        'password': password,
      };
      if (photoBase64 != null) updates['photo_url'] = photoBase64;
      if (birthDate != null && birthDate.isNotEmpty) {
        updates['birth_date'] = birthDate;
      }

      await supabase.from('users').update(updates).eq('id', id);

      await AppSession.login(
        email: trimEmail,
        userId: id,
        userName: trimName,
      );
      return null;
    } catch (e) {
      return 'Gagal update: $e';
    }
  }
}

// ─── FAVORITE SERVICE ─────────────────────────────────────────────────────────
class FavoriteService {
  static Future<void> load() async {
    final id = AppSession.activeUserId;
    if (id == null) return;
    try {
      final res = await supabase
          .from('favorites')
          .select('comic_title')
          .eq('user_id', id);
      final titles = (res as List)
          .map((e) => e['comic_title'] as String)
          .toSet();
      AppData.favorites.value = titles;
    } catch (_) {}
  }

  static Future<void> add(String comicTitle) async {
    final id = AppSession.activeUserId;
    if (id == null) return;
    try {
      await supabase.from('favorites').insert({
        'user_id': id,
        'comic_title': comicTitle,
      });
      final cur = {...AppData.favorites.value}..add(comicTitle);
      AppData.favorites.value = cur;
    } catch (_) {}
  }

  static Future<void> remove(String comicTitle) async {
    final id = AppSession.activeUserId;
    if (id == null) return;
    try {
      await supabase
          .from('favorites')
          .delete()
          .eq('user_id', id)
          .eq('comic_title', comicTitle);
      final cur = {...AppData.favorites.value}..remove(comicTitle);
      AppData.favorites.value = cur;
    } catch (_) {}
  }
}

// ─── HISTORY SERVICE ──────────────────────────────────────────────────────────
class HistoryService {
  static Future<void> load() async {
    final id = AppSession.activeUserId;
    if (id == null) return;
    try {
      final res = await supabase
          .from('history')
          .select('comic_title, episodes_read, total_episodes')
          .eq('user_id', id)
          .order('last_read_at', ascending: false);
      final list = res as List;
      AppData.history.value = list.map((e) => e['comic_title'] as String).toList();
      final meta = <String, Map<String,int>>{};
      final readSets = <String, Set<int>>{};
      for (final e in list) {
        final title = e['comic_title'] as String;
        final eps = (e['episodes_read'] as List?)?.map((x) => x as int).toSet() ?? <int>{};
        meta[title] = {
          'read': eps.length,
          'total': (e['total_episodes'] as int?) ?? 0,
        };
        readSets[title] = eps;
      }
      AppData.historyMeta.value = meta;
      AppData.readSets.value = readSets;
    } catch (_) {}
  }

  static Future<void> add(String comicTitle, {int? episode, int totalEpisodes = 0}) async {
    final id = AppSession.activeUserId;
    if (id == null) return;
    try {
      await supabase.rpc('upsert_history', params: {
        'p_user_id': id,
        'p_comic_title': comicTitle,
        'p_episode': episode,
        'p_total_episodes': totalEpisodes,
      });
      // update in-memory
      final cur = List<String>.from(AppData.history.value);
      cur.remove(comicTitle);
      cur.insert(0, comicTitle);
      AppData.history.value = cur;
      // update readSets
      final sets = Map<String, Set<int>>.from(AppData.readSets.value);
      final curSet = Set<int>.from(sets[comicTitle] ?? {});
      if (episode != null) curSet.add(episode);
      sets[comicTitle] = curSet;
      AppData.readSets.value = sets;
      // update meta
      final meta = Map<String, Map<String,int>>.from(AppData.historyMeta.value);
      final prev = meta[comicTitle] ?? {'read': 0, 'total': totalEpisodes};
      meta[comicTitle] = {
        'read': curSet.length,
        'total': totalEpisodes > 0 ? totalEpisodes : prev['total']!,
      };
      AppData.historyMeta.value = meta;
    } catch (_) {}
  }
}

// ─── COMMENT SERVICE ──────────────────────────────────────────────────────────
class CommentService {
  static Future<List<Map<String, dynamic>>> getComments(int episode) async {
    try {
      final res = await supabase
          .from('comments')
          .select('username, comment, created_at')
          .eq('episode', episode)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(res as List);
    } catch (_) {
      return [];
    }
  }

  static Future<void> addComment({
    required int episode,
    required String comment,
  }) async {
    final id = AppSession.activeUserId;
    final username = AppSession.activeUserName ?? 'Anonim';
    if (id == null) return;
    try {
      await supabase.from('comments').insert({
        'user_id': id,
        'username': username,
        'episode': episode,
        'comment': comment.trim(),
      });
    } catch (_) {}
  }
}

// ─── COMIC SERVICE ────────────────────────────────────────────────────────────
class ComicService {
  static Future<List<Map<String, dynamic>>> searchComics({
    String keyword = '',
    String? genre,
  }) async {
    try {
      final res = await supabase.rpc('search_comics', params: {
        'keyword': keyword,
        'filter_genre': genre,
      });
      return List<Map<String, dynamic>>.from(res as List);
    } catch (_) {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getPopuler() async {
    try {
      final res = await supabase
          .from('v_comics_populer')
          .select()
          .limit(10);
      return List<Map<String, dynamic>>.from(res as List);
    } catch (_) {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getTerbaru() async {
    try {
      final res = await supabase
          .from('v_comics_terbaru')
          .select()
          .limit(10);
      return List<Map<String, dynamic>>.from(res as List);
    } catch (_) {
      return [];
    }
  }

  static Future<void> incrementView(String comicTitle) async {
    try {
      await supabase.rpc('increment_view', params: {
        'comic_title': comicTitle,
      });
    } catch (_) {}
  }
}

// ─── EPISODE PROGRESS SERVICE ────────────────────────────────────────────────
class EpisodeProgressService {
  static Future<void> markRead(String comicTitle, int episode) async {
    final id = AppSession.activeUserId;
    if (id == null) return;
    // Gunakan HistoryService.add dengan episode tracking
    final totals = {
      'Kembali ke Sumpah Pemuda': 4, 'Historia Nusantara': 9,
      'Raja Nusantara': 4, 'Saga of Majapahit': 4,
      'Kemerdekaan Indonesia': 5, '7 Wonders': 10,
    };
    await HistoryService.add(comicTitle,
      episode: episode, totalEpisodes: totals[comicTitle] ?? 0);
  }
}

// ─── LIKE SERVICE ─────────────────────────────────────────────────────────────
class LikeService {
  static final Map<String, bool> _cache = {};

  static String _key(String comic, int ep) => '$comic-ep$ep';

  static Future<Map<String, dynamic>> getStatus(String comic, int ep) async {
    final id = AppSession.activeUserId;
    final k = _key(comic, ep);
    try {
      final countRes = await supabase
          .from('likes')
          .select('id')
          .eq('comic_slug', comic)
          .eq('episode', ep);
      final count = (countRes as List).length;
      bool liked = false;
      if (id != null) {
        if (_cache.containsKey(k)) {
          liked = _cache[k]!;
        } else {
          final res = await supabase.from('likes').select('id')
              .eq('user_id', id).eq('comic_slug', comic).eq('episode', ep).maybeSingle();
          liked = res != null;
          _cache[k] = liked;
        }
      }
      return {'liked': liked, 'count': count};
    } catch (_) {
      return {'liked': false, 'count': 0};
    }
  }

  static Future<Map<String, dynamic>> toggle(String comic, int ep) async {
    final id = AppSession.activeUserId;
    if (id == null) return {'liked': false, 'count': 0};
    final k = _key(comic, ep);
    final current = _cache[k] ?? false;
    try {
      if (current) {
        await supabase.from('likes').delete()
            .eq('user_id', id).eq('comic_slug', comic).eq('episode', ep);
        _cache[k] = false;
      } else {
        await supabase.from('likes').insert(
            {'user_id': id, 'comic_slug': comic, 'episode': ep});
        _cache[k] = true;
      }
      final s = await getStatus(comic, ep);
      return s;
    } catch (_) {
      return {'liked': current, 'count': 0};
    }
  }
}