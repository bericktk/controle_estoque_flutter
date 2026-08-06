class Produto{
    final String id;
    String nome;
    int quantidade;

    Produto({
        required this.id,
        required this.nome,
        required this.quantidade,
    });

    bool necessitaReposicao(){
      return quantidade <= 5;
    }
}