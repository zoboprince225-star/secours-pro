import 'package:flutter/foundation.dart' show immutable;

@immutable
class Centre {
  final String type;
  final String nom;
  final String zone;
  final List<String> numeros;
  final double? lat;
  final double? lng;
  const Centre(this.type, this.nom, this.zone, this.numeros, [this.lat, this.lng]);

  String get id => '$type|$nom';
}

// Source : Centres_de_Protection_Civile_ONPC-v2.xlsx
// Corrections : Bongouanou 0160939393 ; 0799959595 retiré de Ferkessédougou.
// Coordonnées : position approximative de la ville du centre (à valider).
const centresParDefaut = <Centre>[
  Centre('CPC','ABENGOUROU','Abengourou, Bettié, Agnibilékro',['0710595959','0153797979'],6.7297,-3.4964),
  Centre('CPC','ABOISSO','Aboisso, Adiaké, Tiapoum',['0798939393','0586545454','0151939393'],5.4667,-3.2069),
  Centre('CPC','ADZOPE','Adzopé, Akoupé, Yakassé-Attobrou',['0799959595','0564959595','0104959595'],6.1069,-3.8603),
  Centre('CPC','AGBOVILLE','Agboville, Sikensi, Taabo, Tiassalé',['0779645149','0586626262','0104626262','0799020202'],5.9281,-4.2133),
  Centre('CPC','ALEPE','Alépé',['0717464646','0555087908','0151969696'],5.4981,-3.6678),
  Centre('CPC','BIANKOUMA','Biankouma',['0703474747','0161090909'],7.7392,-7.6122),
  Centre('CPC','BONDOUKOU','Bondoukou, Koun-Fao, Sandégué, Tanda, Transua',['0717626262','0566348913','0104727272'],8.0402,-2.8),
  Centre('CPC','BONGOUANOU','Bongouanou, M\'Batto, Arrah',['0710838383','0160939393','0594535353','0574167013'],6.65,-4.2),
  Centre('CPC','BOUAFLE','Bouaflé, Bonon, Gohitafla, Sinfra',['0777362238','0717636363','0104535353'],6.9906,-5.7442),
  Centre('CPC','BOUNA','Bouna, Nassian, Téhini',['0717646464','0104747474','0546150606'],9.2667,-2.9833),
  Centre('CPC','BOUNDIALI','Boundiali, Kouto',['0717262626','0104262626'],9.5167,-6.4833),
  Centre('CPC','DABOU','Dabou, Grand-Lahou, Jacqueville',['0104838383','0564848484','0798838383','0799585858'],5.3256,-4.3769),
  Centre('CPC','DALOA','Daloa, Vavoua',['0788881283','0717424242'],6.8774,-6.4502),
  Centre('CPC','DANANE','Danané',['0717414141','0161446949','0104515151'],7.2597,-8.155),
  Centre('CPC','DAOUKRO','Daoukro, M\'Bahiakro, Ouellé, Prikro',['0151887772','0717585858','0576365858'],7.0586,-3.9633),
  Centre('CPC','DIMBOKRO','Dimbokro, Bocanda, Kousssi-Kouassikro',['0799585858','0595282828','0104989898','0799151515'],6.65,-4.7),
  Centre('CPC','DIVO','Divo, Lakota',['0799151515','0576656565','0101069047','0799818181'],5.8372,-5.3572),
  Centre('CPC','DOROPO','Doropo',['0705656565','0104858585'],9.8,-3.35),
  Centre('CPC','DUEKOUE','Duékoué, Bangolo, Facobly, Kouibly',['0584538045','0717606060','0104979797'],6.7419,-7.3492),
  Centre('CPC','FERKESSEDOUGOU','Ferkessédougou, Kong',['0702616161','0594212121','0153415306'],9.5928,-5.1947),
  Centre('CPC','FRESCO','Fresco',['0758404040'],5.0833,-5.5667),
  Centre('CPC','GAGNOA','Gagnoa, Oumé',['0706868686','0104969696'],6.1319,-5.9506),
  Centre('CPC','GRAND-BASSAM','Grand-Bassam',['0586525252','0104525252','0704717171'],5.2111,-3.7383),
  Centre('CPC','GRAND-LAHOU','Grand-Lahou',['0705151515'],5.1333,-5.0167),
  Centre('CPC','GUIGLO','Guiglo, Bloléquin, Taï, Toulepleu',['0143724986','0759632962','0594292929','0704525252'],6.5436,-7.4936),
  Centre('CPC','ISSIA','Issia',['0714808080'],6.4917,-6.5861),
  Centre('CPC','KATIOLA','Katiola, Dabakala',['0153300148','0705353535','0787563665'],8.1333,-5.1),
  Centre('CPC','KOUTO','Kouto',['0703989898','0153989898'],9.8833,-6.4),
  Centre('CPC','MAN','Man, Zouan-Hounien, Sipilou',['0702797979','0104797979'],7.4125,-7.5539),
  Centre('CPC','MANKONO','Mankono, Dianra, Kounahiri',['0104717171','0717707070'],8.0592,-6.1894),
  Centre('CPC','MINIGNAN','Minignan, Kaniasso',['0702707070','0151949494'],9.9833,-7.55),
  Centre('CPC','NIAKARAMADOUGOU','Niakaramadougou',['0712808080','0101959986'],8.6603,-5.2947),
  Centre('CPC','ODIENNE','Odienné, Gbéléban, Madinani, Samatiguila, Séguélon',['0702616161','0153949494','0556141483'],9.5051,-7.5643),
  Centre('CPC','OUANGOLODOUGOU','Ouangolodougou',['0703868686','0104787878'],9.9667,-5.15),
  Centre('CPC','SAN-PEDRO','San-Pédro',['0706636363','0584030303','0161535353'],4.7485,-6.6363),
  Centre('CPC','SASSANDRA','Sassandra',['0703080808','0102040504'],4.95,-6.0833),
  Centre('CPC','SEGUELA','Séguéla, Kani',['0798767676','0151979797'],7.9611,-6.6731),
  Centre('CPC','SINEMATIALI','Sinématiali',['0711808080'],9.5833,-5.3833),
  Centre('CPC','SOUBRE','Soubré, Buyo, Guéyo, Méagui',['0799020202','0151585858','0748090131'],5.7853,-6.5944),
  Centre('CPC','TENGRELA','Tengréla',['0797595959','0153898989'],10.4833,-6.4),
  Centre('CPC','TOUBA','Touba, Koro, Ouaninou',['0706565656','0104565656'],8.2833,-7.6833),
  Centre('CPC','TOUMODI','Toumodi',['0720232323','0104737373','0556988614'],6.5603,-5.0153),
  Centre('CPC','ZOUKOUGBEU','Zoukougbeu',['0713808080'],6.7667,-6.8667),
  Centre('CPC','ZUENOULA','Zuénoula',['0758303030'],7.4261,-6.05),
  Centre('CPC','TABOU','Tabou',[],4.4231,-7.3528),
  Centre('CPC','GUITRY','Guitry',[],5.5167,-5.1667),
  Centre('CONIS','CONIS','Centre Opérationnel National d’Incendie et de Secours',['0789323232','0574323232','0150323232']),
  Centre('GSPM','GSPM ADJAMÉ','',['0778180180','0103019094'],5.36,-4.02),
  Centre('GSPM','GSPM MARCORY','',['0150197585'],5.305,-3.985),
  Centre('GSPM','GSPM YOPOUGON','',['0103148005'],5.335,-4.07),
  Centre('GSPM','GSPM BINGERVILLE','',['0141121111'],5.3556,-3.8886),
  Centre('GSPM','GSPM N\'ZIANOUAN','',['0151180180']),
  Centre('GSPM','GSPM YAMOUSSOUKRO','',['0101221817'],6.8276,-5.2893),
  Centre('GSPM','GSPM BOUAKÉ','',['0102807603','0140788922'],7.6906,-5.0303),
  Centre('GSPM','GSPM KORHOGO','',['0141018738','0141018739'],9.458,-5.6294),
  Centre('GSPM','GSPM (numéro général)','',['180']),
];
