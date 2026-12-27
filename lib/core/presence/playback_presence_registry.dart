/// 记录各播放会话正在观看的条目，并以最后进入的会话为当前条目。
final class PlaybackPresenceRegistry {
  final Map<Object, int> _subjectsByOwner = <Object, int>{};

  int? get currentSubjectId =>
      _subjectsByOwner.isEmpty ? null : _subjectsByOwner.values.last;

  /// 更新已有会话不会改变其进入顺序。
  void update(Object owner, int subjectId) {
    if (subjectId <= 0) return;
    _subjectsByOwner[owner] = subjectId;
  }

  void clear(Object owner) {
    _subjectsByOwner.remove(owner);
  }
}
