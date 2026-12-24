import 'package:flutter/material.dart';

class Guide {
  final String titre;
  final IconData icone;
  final Color couleur;
  final List<String> etapes;
  const Guide(this.titre, this.icone, this.couleur, this.etapes);
}

String pourVoix(String s) => s
    .replaceAll('PLS', 'position latérale de sécurité')
    .replaceAll('180', 'un huit zéro')
    .replaceAll('185', 'un huit cinq');

const guides = <Guide>[
  Guide('Accident', Icons.car_crash, Colors.orangeAccent, [
    "PROTÉGER : sécurisez la zone (feux de détresse, signalisation, coupez le moteur) sans vous mettre en danger.",
    "ALERTER : appelez le 180 (pompiers) ou le 185 (SAMU). Donnez le lieu exact, le nombre de victimes et leur état.",
    "Ne déplacez pas la victime, sauf danger immédiat (feu, circulation, noyade). Ne retirez pas un casque.",
    "Saignement : appuyez fort et en continu sur la plaie avec un linge propre, sans relâcher.",
    "Victime inconsciente qui respire : allongez-la sur le côté (PLS) et surveillez sa respiration.",
    "Victime inconsciente qui ne respire pas : massage cardiaque, 100 à 120 compressions par minute, au centre de la poitrine, sans interruption jusqu'à l'arrivée des secours.",
    "Couvrez la victime, rassurez-la, ne lui donnez ni à boire ni à manger et restez près d'elle jusqu'aux secours.",
  ]),
  Guide('Incendie', Icons.local_fire_department, Colors.redAccent, [
    "ALERTER : appelez le 180 et donnez l'adresse précise. Prévenez les personnes présentes.",
    "ÉVACUER : sortez sans reprendre d'affaires, fermez les portes derrière vous (sans les verrouiller). Pas d'ascenseur.",
    "Fumée : baissez-vous près du sol, respirez à travers un tissu humide.",
    "Ne touchez pas une porte chaude et ne l'ouvrez pas. Restez à la fenêtre et signalez votre présence.",
    "Petit départ de feu seulement : utilisez un extincteur adapté, en gardant la sortie dans votre dos.",
    "Jamais d'eau sur un feu d'huile, un feu électrique ou une bouteille de gaz.",
    "Si possible et sans risque, coupez le gaz et l'électricité.",
    "Vêtements en feu : arrêtez-vous, couchez-vous et roulez au sol pour étouffer les flammes.",
    "Brûlure : arrosez à l'eau tempérée pendant 10 à 15 minutes, sans retirer les vêtements collés.",
    "Rassemblez-vous à l'extérieur, comptez les personnes et informez les pompiers de toute personne manquante.",
  ]),
  Guide('Malaise', Icons.healing, Colors.lightBlueAccent, [
    "Parlez à la personne : est-elle consciente, répond-elle, respire-t-elle normalement ?",
    "Allongez-la ; jambes surélevées si elle est pâle ou en sueur. Si elle a mal à la poitrine ou du mal à respirer, laissez-la demi-assise.",
    "Appelez le 180 ou le 185 en cas de douleur à la poitrine, difficulté à parler, visage qui se paralyse, faiblesse d'un bras, perte de connaissance ou respiration anormale.",
    "Inconsciente mais qui respire : mettez-la en PLS et surveillez sa respiration.",
    "Elle ne respire pas : massage cardiaque, 100 à 120 compressions par minute, jusqu'à l'arrivée des secours.",
    "Diabétique conscient et fatigué, en sueur : donnez-lui du sucre.",
    "Convulsions : protégez la tête, éloignez les objets, ne mettez rien dans la bouche, puis PLS à la fin de la crise.",
    "Couvrez la personne, rassurez-la et surveillez-la jusqu'aux secours.",
  ]),
];
