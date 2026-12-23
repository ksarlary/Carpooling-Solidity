import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:web3dart/web3dart.dart';

import '../config/blockchain_config.dart';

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
  Future<BigInt> nombreTrajets() async {
    final contrat = await chargerContrat();

    final resultat = await _client.call(
      contract: contrat,
      function: contrat.function('rideCount'),
      params: [],
    );

    return resultat.first as BigInt;
  }

  Future<void> fermer() => _client.dispose();
}