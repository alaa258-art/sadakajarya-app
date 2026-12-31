import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

class QuranAudioPlayer extends StatefulWidget {
  final int surahNumber;
  final int ayahCount;
  final ValueChanged<int?>? onAyahChanged;

  const QuranAudioPlayer({
    super.key,
    required this.surahNumber,
    required this.ayahCount,
    this.onAyahChanged,
  });

  @override
  State<QuranAudioPlayer> createState() => _QuranAudioPlayerState();
}

enum _PlayMode { surah, ayahByAyah }

class _QuranAudioPlayerState extends State<QuranAudioPlayer> {
  final AudioPlayer _player = AudioPlayer();

  late Future<List<QuranReciter>> _future;

  List<QuranReciter> _reciters = const [];
  QuranReciter? _selected;
  _AyahReciter _ayahReciter = _ayahReciters.first;
  _PlayMode _mode = _PlayMode.surah;
  bool _loadingAudio = false;
  String? _message;
  int? _currentAyah;
  bool _stopping = false;
  bool _suppressComplete = false;
  bool _advancing = false;
  int _playRequestId = 0;
  int? _lastAutoAdvancedFromAyah;

  @override
  void initState() {
    super.initState();
    _future = _loadReciters();
    _player.playerStateStream.listen((state) {
      if (!mounted || _stopping || _suppressComplete || _advancing) return;
      if (_mode == _PlayMode.ayahByAyah &&
          state.processingState == ProcessingState.completed) {
        final finishedAyah = _currentAyah;
        if (finishedAyah == null) return;
        // تجاهل حدث اكتمال مكرر لنفس الآية (يحدث على بعض منصات iOS/الويب).
        if (_lastAutoAdvancedFromAyah == finishedAyah) return;
        _lastAutoAdvancedFromAyah = finishedAyah;
        _advancing = true;
        _playNextAyah(fromAyah: finishedAyah).whenComplete(() {
          _advancing = false;
        });
      } else if (state.processingState != ProcessingState.completed) {
        // نسمح بالتقدم التلقائي مرة أخرى عند بدء/تشغيل آية جديدة.
        if (_currentAyah != _lastAutoAdvancedFromAyah) {
          _lastAutoAdvancedFromAyah = null;
        }
      }
    });
  }

  @override
  void dispose() {
    _stopping = true;
    _player.dispose();
    super.dispose();
  }

  void _setCurrentAyah(int? ayah) {
    _currentAyah = ayah;
    widget.onAyahChanged?.call(ayah);
    if (mounted) setState(() {});
  }

  Future<List<QuranReciter>> _loadReciters() async {
    final uri = Uri.parse(
      'https://www.mp3quran.net/api/v3/reciters?language=ar',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('تعذّر تحميل قائمة القرّاء');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final recitersJson = json['reciters'] as List<dynamic>;

    final reciters = <QuranReciter>[];

    for (final item in recitersJson) {
      final reciter = QuranReciter.fromJson(
        item as Map<String, dynamic>,
      );

      if (reciter.audioUrlForSurah(widget.surahNumber) != null) {
        reciters.add(reciter);
      }
    }

    reciters.sort((a, b) => a.name.compareTo(b.name));

    if (mounted && reciters.isNotEmpty) {
      setState(() {
        _reciters = reciters;
        _selected = _pickPreferredReciter(reciters);
      });
    }

    return reciters;
  }

  QuranReciter _pickPreferredReciter(List<QuranReciter> reciters) {
    final preferredNames = [
      'العفاسي',
      'المنشاوي',
      'عبد الباسط',
      'الحصري',
      'السديس',
    ];

    for (final preferred in preferredNames) {
      final matches = reciters.where(
        (reciter) => reciter.name.contains(preferred),
      );

      if (matches.isNotEmpty) {
        return matches.first;
      }
    }

    return reciters.first;
  }

  Future<void> _playSelected() async {
    if (_mode == _PlayMode.ayahByAyah) {
      await _playAyah(_currentAyah ?? 1);
      return;
    }

    final selected = _selected;

    if (selected == null) {
      return;
    }

    final url = selected.audioUrlForSurah(widget.surahNumber);

    if (url == null) {
      setState(() {
        _message = 'هذا القارئ لا يملك تلاوة لهذه السورة';
      });
      return;
    }

    setState(() {
      _loadingAudio = true;
      _message = null;
    });

    try {
      await _player.setUrl(url);
      await _player.play();
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _message = 'تعذّر تشغيل التلاوة. تأكد من اتصال الإنترنت.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingAudio = false;
        });
      }
    }
  }

  Future<void> _playAyah(int ayah) async {
    if (ayah < 1 || ayah > widget.ayahCount) return;
    final requestId = ++_playRequestId;
    final url = _ayahReciter.urlFor(widget.surahNumber, ayah);
    setState(() {
      _loadingAudio = true;
      _message = null;
      _suppressComplete = false;
    });
    _setCurrentAyah(ayah);
    try {
      await _player.stop();
      if (!mounted || requestId != _playRequestId) return;
      await _player.setUrl(url);
      if (!mounted || requestId != _playRequestId) return;
      setState(() {
        _loadingAudio = false;
      });
      await _player.play();
    } catch (_) {
      if (!mounted || requestId != _playRequestId) return;
      setState(() {
        _message = 'تعذّر تشغيل الآية. تأكد من اتصال الإنترنت ثم أعد المحاولة.';
        _loadingAudio = false;
      });
    }
  }

  Future<void> _playNextAyah({int? fromAyah}) async {
    final next = (fromAyah ?? _currentAyah ?? 0) + 1;
    if (next > widget.ayahCount) {
      _setCurrentAyah(null);
      return;
    }
    await _playAyah(next);
  }

  Future<void> _playPrevAyah() async {
    final prev = (_currentAyah ?? 2) - 1;
    if (prev < 1) return;
    await _playAyah(prev);
  }

  Future<void> _togglePlayback() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      if (_mode == _PlayMode.ayahByAyah) {
        if (_player.processingState == ProcessingState.completed || _currentAyah == null) {
          await _playAyah(_currentAyah ?? 1);
        } else if (_player.audioSource == null) {
          await _playAyah(_currentAyah ?? 1);
        } else {
          await _player.play();
        }
      } else {
        if (_player.audioSource == null || _player.processingState == ProcessingState.completed) {
          await _playSelected();
        } else {
          await _player.play();
        }
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _stop() async {
    _suppressComplete = true;
    _advancing = false;
    _playRequestId++;
    _lastAutoAdvancedFromAyah = null;
    await _player.stop();
    _setCurrentAyah(null);
    _suppressComplete = false;

    if (mounted) {
      setState(() {});
    }
  }

  void _retry() {
    if (_mode == _PlayMode.ayahByAyah) {
      _playAyah(_currentAyah ?? 1);
      return;
    }
    setState(() {
      _message = null;
      _future = _loadReciters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<QuranReciter>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done && _mode == _PlayMode.surah && _reciters.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Expanded(child: Text('جاري تحميل أسماء القرّاء...')),
                ],
              ),
            ),
          );
        }

        final surahLoadFailed = snapshot.hasError && _reciters.isEmpty && _mode == _PlayMode.surah;
        if (surahLoadFailed) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'تعذّر تحميل أسماء القرّاء. تحقق من اتصال الإنترنت.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('إعادة المحاولة'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.volume_up_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'تلاوة السورة',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SegmentedButton<_PlayMode>(
                  segments: const [
                    ButtonSegment(value: _PlayMode.surah, label: Text('السورة كاملة')),
                    ButtonSegment(value: _PlayMode.ayahByAyah, label: Text('آية بآية (تمييز)')),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (v) async {
                    _suppressComplete = true;
                    _advancing = false;
                    _playRequestId++;
                    _lastAutoAdvancedFromAyah = null;
                    await _player.stop();
                    _suppressComplete = false;
                    _setCurrentAyah(null);
                    setState(() {
                      _mode = v.first;
                      _message = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
                if (_mode == _PlayMode.surah) ...[
                  if (_reciters.isNotEmpty)
                    DropdownButtonFormField<QuranReciter>(
                      value: _selected,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'اختر القارئ',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final reciter in _reciters)
                          DropdownMenuItem(
                            value: reciter,
                            child: Text(
                              reciter.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (reciter) async {
                        _suppressComplete = true;
                        _playRequestId++;
                        _lastAutoAdvancedFromAyah = null;
                        await _player.stop();
                        _suppressComplete = false;

                        setState(() {
                          _selected = reciter;
                          _message = null;
                        });
                      },
                    )
                  else
                    const Text('سيتم تحميل قائمة القرّاء عند الاتصال بالإنترنت.'),
                ] else ...[
                  DropdownButtonFormField<_AyahReciter>(
                    value: _ayahReciter,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'اختر القارئ (آية بآية)',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final r in _ayahReciters)
                        DropdownMenuItem(
                          value: r,
                          child: Text(r.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (r) async {
                      if (r == null) return;
                      final wasPlaying = _player.playing;
                      final current = _currentAyah;
                      _suppressComplete = true;
                      _playRequestId++;
                      _lastAutoAdvancedFromAyah = null;
                      await _player.stop();
                      _suppressComplete = false;
                      setState(() {
                        _ayahReciter = r;
                        _message = null;
                      });
                      if (current != null) {
                        _setCurrentAyah(current);
                        if (wasPlaying) {
                          await _playAyah(current);
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentAyah == null
                        ? 'اضغط تشغيل لبدء التلاوة آية بآية مع تمييز الآية الحالية.'
                        : 'الآية الحالية: ${_arabicNumber(_currentAyah!)} من ${_arabicNumber(widget.ayahCount)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 12),
                StreamBuilder<PlayerState>(
                  stream: _player.playerStateStream,
                  builder: (context, snapshot) {
                    final playing = _player.playing;

                    return Row(
                      children: [
                        if (_mode == _PlayMode.ayahByAyah)
                          IconButton(
                            tooltip: 'الآية السابقة',
                            onPressed: _loadingAudio ? null : _playPrevAyah,
                            icon: const Icon(Icons.skip_next),
                          ),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed:
                                _loadingAudio ? null : _togglePlayback,
                            icon: _loadingAudio
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    playing
                                        ? Icons.pause
                                        : Icons.play_arrow,
                                  ),
                            label: Text(playing ? 'إيقاف مؤقت' : 'تشغيل'),
                          ),
                        ),
                        if (_mode == _PlayMode.ayahByAyah)
                          IconButton(
                            tooltip: 'الآية التالية',
                            onPressed: _loadingAudio ? null : _playNextAyah,
                            icon: const Icon(Icons.skip_previous),
                          ),
                        const SizedBox(width: 4),
                        OutlinedButton.icon(
                          onPressed: _stop,
                          icon: const Icon(Icons.stop),
                          label: const Text('إيقاف'),
                        ),
                      ],
                    );
                  },
                ),
                if (_mode == _PlayMode.surah)
                  StreamBuilder<Duration>(
                    stream: _player.positionStream,
                    builder: (context, snapshot) {
                      final position = snapshot.data ?? Duration.zero;
                      final duration = _player.duration ?? Duration.zero;

                      final progress = duration.inMilliseconds == 0
                          ? 0.0
                          : position.inMilliseconds /
                              duration.inMilliseconds;

                      return Column(
                        children: [
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${_formatDuration(position)} / ${_formatDuration(duration)}',
                            textDirection: TextDirection.ltr,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      );
                    },
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(
                      value: _currentAyah == null ? 0 : _currentAyah! / widget.ayahCount,
                    ),
                  ),
                if (_message != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _message!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: _loadingAudio ? null : _retry,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('إعادة المحاولة'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  String _arabicNumber(int number) {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return number.toString().split('').map((c) => digits[int.parse(c)]).join();
  }
}

class _AyahReciter {
  final String name;
  final String folder; // everyayah.com folder

  const _AyahReciter({required this.name, required this.folder});

  String urlFor(int surah, int ayah) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$folder/$s$a.mp3';
  }
}

const _ayahReciters = <_AyahReciter>[
  _AyahReciter(name: 'مشاري العفاسي', folder: 'Alafasy_128kbps'),
  _AyahReciter(name: 'عبد الباسط (مرتل)', folder: 'Abdul_Basit_Murattal_192kbps'),
  _AyahReciter(name: 'محمود خليل الحصري', folder: 'Husary_128kbps'),
  _AyahReciter(name: 'محمد صديق المنشاوي', folder: 'Minshawy_Murattal_128kbps'),
  _AyahReciter(name: 'ماهر المعيقلي', folder: 'MaherAlMuaiqly128kbps'),
];

class QuranReciter {
  final int id;
  final String name;
  final List<QuranMoshaf> moshafs;

  const QuranReciter({
    required this.id,
    required this.name,
    required this.moshafs,
  });

  factory QuranReciter.fromJson(Map<String, dynamic> json) {
    final moshafsJson = (json['moshaf'] as List<dynamic>? ?? []);

    return QuranReciter(
      id: json['id'] as int,
      name: json['name'] as String,
      moshafs: [
        for (final item in moshafsJson)
          QuranMoshaf.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  String? audioUrlForSurah(int surahNumber) {
    final padded = surahNumber.toString().padLeft(3, '0');

    for (final moshaf in moshafs) {
      if (!moshaf.hasSurah(surahNumber)) {
        continue;
      }

      final server = moshaf.server.endsWith('/')
          ? moshaf.server
          : '${moshaf.server}/';

      return '$server$padded.mp3';
    }

    return null;
  }
}

class QuranMoshaf {
  final String name;
  final String server;
  final Set<int> surahs;

  const QuranMoshaf({
    required this.name,
    required this.server,
    required this.surahs,
  });

  factory QuranMoshaf.fromJson(Map<String, dynamic> json) {
    final surahList = json['surah_list']?.toString() ?? '';

    return QuranMoshaf(
      name: json['name']?.toString() ?? '',
      server: json['server']?.toString() ?? '',
      surahs: surahList
          .split(',')
          .where((value) => value.trim().isNotEmpty)
          .map((value) => int.tryParse(value.trim()))
          .whereType<int>()
          .toSet(),
    );
  }

  bool hasSurah(int surahNumber) {
    return server.isNotEmpty && surahs.contains(surahNumber);
  }
}
