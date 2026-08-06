// Imports
import 'package:controle_estoque/models/produtos.dart';
import 'package:flutter/material.dart';

// Classe HomeScreen
class HomeScreen extends StatefulWidget{
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// Classe _HomeScreenState -> Gerenciar o estado da tela;
class _HomeScreenState extends State<HomeScreen>{

  final List<Produto> _produtos = [];

// Atributos de Controle de Texto
  final _nomeController = TextEditingController();
  final _quantidadeController = TextEditingController();

  @override
  void dispose(){
    _nomeController.dispose();
    _quantidadeController.dispose();

    super.dispose();
  }

// Métodos

// Adicionar Produtos
  void _adicionarProduto(){
    final nomeProduto = _nomeController.text;
    final quantidadeProduto = _quantidadeController.text;

    final quantidade = int.tryParse(quantidadeProduto);

    final mensagemErro = _validarCampos(nomeProduto, quantidade);

    if (mensagemErro != null) {
      final mensagemSnack = SnackBar(
          content: Text(mensagemErro),
        );

        ScaffoldMessenger.of(context).showSnackBar(mensagemSnack);

        return;

    }

      try{
        Produto produtoExistente = _produtos.firstWhere(
          (produto) => produto.nome.toLowerCase() == nomeProduto.toLowerCase()
        );

        setState(() {
          produtoExistente.quantidade += quantidade!;
        });

        _mostrarMensagem("Produto atualizado com sucesso!");

        _limparCampos();

        return;

      } on StateError{
        Produto novoProduto = Produto(
          id: _gerarId(), 
          nome: nomeProduto, 
          quantidade: quantidade!,
        );

        
        setState(() {
          _produtos.add(novoProduto);
        });

        _mostrarMensagem("Produto adiconado com sucesso!");

        _limparCampos();

      return;

      } catch(e) {
        _mostrarMensagem("Erro ao adicionar o produto $e");
      }
  }

// Limpar os campos nome e quantidade
  void _limparCampos(){
    _nomeController.clear();
    _quantidadeController.clear();
  }

  // Mostrar as mensagens
  void _mostrarMensagem(String mensagem) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(mensagem),
    ),
  );
}

// Excluir Produtos
  void _confirmarExclusao(int index){
    showDialog(
      context: context, 
      builder: (BuildContext context){
        return AlertDialog(
          title: Text("Confirmar Exclusão"),
          content: Text("Tem certeza que deseja excluir o produto?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Cancelar"),
            ),

            TextButton(
              onPressed: (){
                Navigator.of(context).pop();
                setState(() {
                  _produtos.removeAt(index);
                });
                _mostrarMensagem("Produto excluido com sucesso!");
              }, 
              child: Text("Excluir", style: TextStyle(color: Colors.red)),
            )
          ],
        );
      }
      );
  }

// Validar formulário
  String? _validarCampos(String nomeProduto, int? quantidadeProduto){
    if(nomeProduto.isEmpty || quantidadeProduto == null){
      return "O nome ou a quantidade do produto não pode está vazio!";
    }else if(quantidadeProduto < 0){
      return "O valor não pode ser negativo!";
    }else{
      return null;
    }
  }

// Gerando o ID no formato de String
  String _gerarId(){
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

// Criar o Produto

// build()
  @override
  Widget build(BuildContext context){
    return Scaffold(
        appBar: AppBar(title: const Text("Controle de Estoque")),
        body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
                    children: [
                      TextField(
                        controller: _nomeController,
                        decoration: InputDecoration(labelText: "Nome do Produto"),
                      ),
                      const SizedBox(
                        height: 25,
                      ),
                      TextField(
                        controller: _quantidadeController,
                        decoration: const InputDecoration(labelText: "Quantidade do Produto"),
                        keyboardType: TextInputType.number,
                      ),
                      ElevatedButton(
                        onPressed: _adicionarProduto, 
                        child: Text("Cadastrar Produto")),

                      Expanded(child: 
                      ListView.builder(
                        itemCount: _produtos.length,
                        itemBuilder: (context, index){
                          final produto = _produtos[index];
                          return Card(
                            color: produto.necessitaReposicao() ? Colors.red.shade50 : null,
                            child: ListTile(
                            leading: CircleAvatar(
                              child: Text(produto.quantidade.toString()),
                            ),
                            title: Text(
                              produto.nome
                            ),
                            subtitle: Text("ID: ${produto.id}"),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _confirmarExclusao(index),
                            ),
                          )
                          );
                        }
                          ),
                      ),
                    ],
            ),
          ),
        );
  }
}


