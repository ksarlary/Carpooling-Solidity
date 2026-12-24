import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:web3dart/web3dart.dart';

import '../config/blockchain_config.dart';
import '../models/ride.dart';

class Web3Service {
  final Web3Client _client;

  Web3Service()
      : _client = Web3Client(
          BlockchainConfig.rpcUrl,
          http.Client(),
        );

  // Vérifier la connexion à Sepolia
  Future<int> dernierBloc() async {
    final chainId = await _client.getChainId();

    if (chainId != BigInt.from(BlockchainConfig.chainId)) {
      throw Exception('Réseau incorrect');
    }

    return _client.getBlockNumber();
  }

  // Charger le contrat depuis son ABI
  Future<DeployedContract> chargerContrat() async {
    final abiJson = await rootBundle.loadString(
      'assets/abi/carpooling.json',
    );

    return DeployedContract(
      ContractAbi.fromJson(abiJson, 'Carpooling'),
      EthereumAddress.fromHex(BlockchainConfig.adresseCarpooling),
    );
  }

  // Récupérer le nombre de trajets
  Future<BigInt> nombreTrajets(DeployedContract contrat) async {
    final resultat = await _client.call(
      contract: contrat,
      function: contrat.function('rideCount'),
      params: [],
    );

    return resultat.first as BigInt;
  }

  // Récupérer les informations d'un trajet
  Future<Ride> lireTrajet(DeployedContract contrat, int id) async {
    final resultat = await _client.call(
      contract: contrat,
      function: contrat.function('getRide'),
      params: [BigInt.from(id)],
    );

    final champs = resultat.single as List<dynamic>;
    final secondes = champs[3] as BigInt;

    return Ride(
      start: champs[1] as String,
      destination: champs[2] as String,
      departure: DateTime.fromMillisecondsSinceEpoch(
        secondes.toInt() * 1000,
      ),
      seatsRemaining: (champs[4] as BigInt).toInt(),
      fareWei: champs[5] as BigInt,
      depositWei: champs[6] as BigInt,
    );
  }

  // Récupérer tous les trajets du contrat
  Future<Map<int, Ride>> lireTrajets() async {
    const delai = Duration(seconds: 15);

    final contrat = await chargerContrat();
    final nombre = await nombreTrajets(contrat).timeout(delai);

    final trajets = <int, Ride>{};

    for (int id = 1; id <= nombre.toInt(); id++) {
      final trajet = await lireTrajet(contrat, id).timeout(delai);
      trajets[id] = trajet;
    }

    return trajets;
  }

  Future<void> fermer() => _client.dispose();
}