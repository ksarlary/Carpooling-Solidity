class BlockchainConfig {
  static const String rpcUrl =
      'https://ethereum-sepolia-rpc.publicnode.com';

  // Identifiant du réseau Sepolia
  static const int chainId = 11155111;

  // Adresse du contrat Carpooling
  static const String adresseCarpooling = '';

  static bool get estConfigure =>
      adresseCarpooling.isNotEmpty;
}