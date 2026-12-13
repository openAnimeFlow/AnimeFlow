import 'image_five_item.dart';
import 'interest_item.dart';
import 'rating_item.dart';

class SubjectsInfoItem {
  final Airtime? airtime;
  final Collection collection;
  final int eps;
  final int id;
  final List<Infobox> infobox;
  final String info;
  final List<String> metaTags;
  final bool locked;
  final String name;
  final String? nameCN;
  final bool nsfw;
  final Platform platform;
  final RatingItem rating;
  final int redirect;
  final bool series;
  final int seriesEntry;
  final String summary;
  final int type;
  final int volumes;
  final List<Tags> tags;
  final ImageFiveItem images;
  final InterestItem? interest;

  SubjectsInfoItem({
    required this.airtime,
    required this.collection,
    required this.eps,
    required this.id,
    required this.infobox,
    required this.info,
    required this.metaTags,
    required this.locked,
    required this.name,
    this.nameCN,
    required this.nsfw,
    required this.platform,
    required this.rating,
    required this.redirect,
    required this.series,
    required this.seriesEntry,
    required this.summary,
    required this.type,
    required this.volumes,
    required this.tags,
    required this.images,
    this.interest,
  });

  List<String> get subjectAliases => infobox
      .where((item) => item.key == '别名')
      .expand((item) => item.values.map((e) => e.v))
      .toList();

  SubjectsInfoItem.fromJson(Map<String, dynamic> json)
      : airtime = json['airtime'] is Map
            ? Airtime.fromJson(Map<String, dynamic>.from(json['airtime']))
            : null,
        collection = Collection.fromJson(json['collection']),
        eps = json['eps'],
        id = json['id'],
        infobox =
            (json['infobox'] as List).map((e) => Infobox.fromJson(e)).toList(),
        info = json['info'],
        metaTags = List<String>.from(json['metaTags']),
        locked = json['locked'],
        name = json['name'],
        nameCN = json['nameCN'] as String?,
        nsfw = json['nsfw'],
        platform = Platform.fromJson(json['platform']),
        rating = RatingItem.fromJson(json['rating']),
        redirect = json['redirect'],
        series = json['series'],
        seriesEntry = json['seriesEntry'],
        summary = json['summary'],
        type = json['type'],
        volumes = json['volumes'],
        tags = (json['tags'] as List).map((e) => Tags.fromJson(e)).toList(),
        images = ImageFiveItem.fromJson(json['images']),
        interest = json['interest'] != null
            ? InterestItem.fromJson(json['interest'])
            : null;

  Map<String, dynamic> toJson() => {
        'airtime': airtime?.toJson(),
        'collection': collection.toJson(),
        'eps': eps,
        'id': id,
        'infobox': infobox.map((item) => item.toJson()).toList(),
        'info': info,
        'metaTags': metaTags,
        'locked': locked,
        'name': name,
        'nameCN': nameCN,
        'nsfw': nsfw,
        'platform': platform.toJson(),
        'rating': rating.toJson(),
        'redirect': redirect,
        'series': series,
        'seriesEntry': seriesEntry,
        'summary': summary,
        'type': type,
        'volumes': volumes,
        'tags': tags.map((item) => item.toJson()).toList(),
        'images': images.toJson(),
        'interest': interest?.toJson(),
      };

  SubjectsInfoItem copyWith(
      {InterestItem? interest, bool clearInterest = false}) {
    return SubjectsInfoItem(
      airtime: airtime,
      collection: collection,
      eps: eps,
      id: id,
      infobox: infobox,
      info: info,
      metaTags: metaTags,
      locked: locked,
      name: name,
      nameCN: nameCN,
      nsfw: nsfw,
      platform: platform,
      rating: rating,
      redirect: redirect,
      series: series,
      seriesEntry: seriesEntry,
      summary: summary,
      type: type,
      volumes: volumes,
      tags: tags,
      images: images,
      interest: clearInterest ? null : interest ?? this.interest,
    );
  }
}

class Airtime {
  final String date;
  final int month;
  final int weekday;
  final int year;

  Airtime({
    required this.date,
    required this.month,
    required this.weekday,
    required this.year,
  });

  Airtime.fromJson(Map<String, dynamic> json)
      : date = json['date'],
        month = json['month'],
        weekday = json['weekday'],
        year = json['year'];

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'month': month,
      'weekday': weekday,
      'year': year,
    };
  }
}

class Collection {
  final Map<String, int> data;

  Collection({required this.data});

  Collection.fromJson(Map<String, dynamic> json)
      : data = Map<String, int>.from(json);

  Map<String, dynamic> toJson() => Map<String, int>.from(data);
}

class Infobox {
  final String key;
  final List<Values> values;

  Infobox({
    required this.key,
    required this.values,
  });

  Infobox.fromJson(Map<String, dynamic> json)
      : key = json['key'],
        values =
            (json['values'] as List).map((e) => Values.fromJson(e)).toList();

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'values': values.map((e) => e.toJson()).toList(),
    };
  }
}

class Values {
  final String v;

  Values({required this.v});

  Values.fromJson(Map<String, dynamic> json) : v = json['v'];

  Map<String, dynamic> toJson() {
    return {'v': v};
  }
}

class Platform {
  final int id;
  final String type;
  final String typeCN;
  final String alias;
  final int order;
  final bool enableHeader;
  final String wikiTpl;

  Platform({
    required this.id,
    required this.type,
    required this.typeCN,
    required this.alias,
    required this.order,
    required this.enableHeader,
    required this.wikiTpl,
  });

  Platform.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        type = json['type'],
        typeCN = json['typeCN'],
        alias = json['alias'],
        order = json['order'],
        enableHeader = json['enableHeader'],
        wikiTpl = json['wikiTpl'];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'typeCN': typeCN,
      'alias': alias,
      'order': order,
      'enableHeader': enableHeader,
      'wikiTpl': wikiTpl,
    };
  }
}

class Tags {
  final String name;
  final int count;

  Tags({
    required this.name,
    required this.count,
  });

  Tags.fromJson(Map<String, dynamic> json)
      : name = json['name'],
        count = json['count'];

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'count': count,
    };
  }
}
