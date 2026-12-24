class BlockchainConfig {
  static const String rpcUrl =
      'https://ethereum-sepolia-rpc.publicnode.com';

  // Identifiant du réseau Sepolia
  static const int chainId = 11155111;

  // Adresse du contrat Carpooling
  static const String adresseCarpooling = '0x83d0FAEe966fc65761d70a7A273E96D3c212027C';

  static bool get estConfigure =>
      adresseCarpooling.isNotEmpty;
}