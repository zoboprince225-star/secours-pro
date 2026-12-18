class Centre {
  final String type;
  final String nom;
  final String zone;
  final List<String> numeros;
  const Centre(this.type, this.nom, this.zone, this.numeros);

  String get id => '$type|$nom';
}

// Source : Centres_de_Protection_Civile_ONPC-v2.xlsx
// Corrections : Bongouanou 0160939393 ; 0799959595 retiré de Ferkessédougou.
const centres = <Centre>[
  Centre('CPC','ABENGOUROU','Abengourou, Bettié, Agnibilékro',['0710595959','0153797979']),
  Centre('CPC','ABOISSO','Aboisso, Adiaké, Tiapoum',['0798939393','0586545454','0151939393']),
  Centre('CPC','ADZOPE','Adzopé, Akoupé, Yakassé-Attobrou',['0799959595','0564959595','0104959595']),
  Centre('CPC','AGBOVILLE','Agboville, Sikensi, Taabo, Tiassalé',['0779645149','0586626262','0104626262','0799020202']),
  Centre('CPC','ALEPE','Alépé',['0717464646','0555087908','0151969696']),
  Centre('CPC','BIANKOUMA','Biankouma',['0703474747','0161090909']),
  Centre('CPC','BONDOUKOU','Bondoukou, Koun-Fao, Sandégué, Tanda, Transua',['0717626262','0566348913','0104727272']),
  Centre('CPC','BONGOUANOU','Bongouanou, M\'Batto, Arrah',['0710838383','0160939393','0594535353','0574167013']),
  Centre('CPC','BOUAFLE','Bouaflé, Bonon, Gohitafla, Sinfra',['0777362238','0717636363','0104535353']),
  Centre('CPC','BOUNA','Bouna, Nassian, Téhini',['0717646464','0104747474','0546150606']),
  Centre('CPC','BOUNDIALI','Boundiali, Kouto',['0717262626','0104262626']),
  Centre('CPC','DABOU','Dabou, Grand-Lahou, Jacqueville',['0104838383','0564848484','0798838383','0799585858']),
  Centre('CPC','DALOA','Daloa, Vavoua',['0788881283','0717424242']),
  Centre('CPC','DANANE','Danané',['0717414141','0161446949','0104515151']),
  Centre('CPC','DAOUKRO','Daoukro, M\'Bahiakro, Ouellé, Prikro',['0151887772','0717585858','0576365858']),
  Centre('CPC','DIMBOKRO','Dimbokro, Bocanda, Kousssi-Kouassikro',['0799585858','0595282828','0104989898','0799151515']),
  Centre('CPC','DIVO','Divo, Lakota',['0799151515','0576656565','0101069047','0799818181']),
  Centre('CPC','DOROPO','Doropo',['0705656565','0104858585']),
  Centre('CPC','DUEKOUE','Duékoué, Bangolo, Facobly, Kouibly',['0584538045','0717606060','0104979797']),
  Centre('CPC','FERKESSEDOUGOU','Ferkessédougou, Kong',['0702616161','0594212121','0153415306']),
  Centre('CPC','FRESCO','Fresco',['0758404040']),
  Centre('CPC','GAGNOA','Gagnoa, Oumé',['0706868686','0104969696']),
  Centre('CPC','GRAND-BASSAM','Grand-Bassam',['0586525252','0104525252','0704717171']),
  Centre('CPC','GRAND-LAHOU','Grand-Lahou',['0705151515']),
  Centre('CPC','GUIGLO','Guiglo, Bloléquin, Taï, Toulepleu',['0143724986','0759632962','0594292929','0704525252']),
  Centre('CPC','ISSIA','Issia',['0714808080']),
  Centre('CPC','KATIOLA','Katiola, Dabakala',['0153300148','0705353535','0787563665']),
  Centre('CPC','KOUTO','Kouto',['0703989898','0153989898']),
  Centre('CPC','MAN','Man, Zouan-Hounien, Sipilou',['0702797979','0104797979']),
  Centre('CPC','MANKONO','Mankono, Dianra, Kounahiri',['0104717171','0717707070']),
  Centre('CPC','MINIGNAN','Minignan, Kaniasso',['0702707070','0151949494']),
  Centre('CPC','NIAKARAMADOUGOU','Niakaramadougou',['0712808080','0101959986']),
  Centre('CPC','ODIENNE','Odienné, Gbéléban, Madinani, Samatiguila, Séguélon',['0702616161','0153949494','0556141483']),
  Centre('CPC','OUANGOLODOUGOU','Ouangolodougou',['0703868686','0104787878']),
  Centre('CPC','SAN-PEDRO','San-Pédro',['0706636363','0584030303','0161535353']),
  Centre('CPC','SASSANDRA','Sassandra',['0703080808','0102040504']),
  Centre('CPC','SEGUELA','Séguéla, Kani',['0798767676','0151979797']),
  Centre('CPC','SINEMATIALI','Sinématiali',['0711808080']),
  Centre('CPC','SOUBRE','Soubré, Buyo, Guéyo, Méagui',['0799020202','0151585858','0748090131']),
  Centre('CPC','TENGRELA','Tengréla',['0797595959','0153898989']),
  Centre('CPC','TOUBA','Touba, Koro, Ouaninou',['0706565656','0104565656']),
  Centre('CPC','TOUMODI','Toumodi',['0720232323','0104737373','0556988614']),
  Centre('CPC','ZOUKOUGBEU','Zoukougbeu',['0713808080']),
  Centre('CPC','ZUENOULA','Zuénoula',['0758303030']),
  Centre('CPC','TABOU','Tabou',[]),
  Centre('CPC','GUITRY','Guitry',[]),
  Centre('CONIS','CONIS','Centre Opérationnel National d’Incendie et de Secours',['0789323232','0574323232','0150323232']),
  Centre('GSPM','GSPM ADJAMÉ','',['0778180180','0103019094']),
  Centre('GSPM','GSPM MARCORY','',['0150197585']),
  Centre('GSPM','GSPM YOPOUGON','',['0103148005']),
  Centre('GSPM','GSPM BINGERVILLE','',['0141121111']),
  Centre('GSPM','GSPM N\'ZIANOUAN','',['0151180180']),
  Centre('GSPM','GSPM YAMOUSSOUKRO','',['0101221817']),
  Centre('GSPM','GSPM BOUAKÉ','',['0102807603','0140788922']),
  Centre('GSPM','GSPM KORHOGO','',['0141018738','0141018739']),
  Centre('GSPM','GSPM (numéro général)','',['180']),
];
