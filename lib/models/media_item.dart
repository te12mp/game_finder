abstract class MediaItem {
  int get id;

  String getTitle();

  String getSubtitle();

  String summary();

  String formattedHeader() => '${getTitle()} — ${getSubtitle()}';
}
