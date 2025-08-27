import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lista de Compras',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: ListaCompras(),
    );
  }
}

// StatefulWidget ListaCompras
class ListaCompras extends StatefulWidget {
  @override
  State createState() => ListaComprasState();
}

// State de ListaCompras
class ListaComprasState extends State<ListaCompras> {
  // Lista de itens pré-definidos para o dropdown com itens mais reais.
  List<String> _itensDisponiveis = [
    'Leite',
    'Ovos',
    'Pão Integral',
    'Queijo Muçarela',
    'Peito de Frango',
    'Arroz',
    'Feijão Carioca',
    'Macarrão',
    'Tomate',
    'Cebola',
    'Alface',
    'Café',
    'Azeite',
    'Sabão em Pó',
    'Bolacha',
    'Requeijão',
    'Chá',
    'Chocolate',
    'Farinha de Trigo',
    'Leite em Pó',
    'Manteiga',
  ];

  // A lista de compras atual, onde a chave é o item e o valor é um mapa com 'comprado' e 'quantidade'.
  final Map<String, Map<String, dynamic>> _itensComprados = {};

  // O item atualmente selecionado no dropdown.
  String? _itemSelecionado;

  // Variável de estado para controlar a ordenação da lista.
  bool _ordenarPorNome = false;

  @override
  void initState() {
    super.initState();
    // Carrega a lista de itens disponíveis e a lista de compras ao iniciar o aplicativo.
    _carregarItensDisponiveis();
    _carregarItensComprados();
    // Inicializa o item selecionado.
    if (_itensDisponiveis.isNotEmpty) {
      _itemSelecionado = _itensDisponiveis.first;
    }
  }

  // Função para carregar os itens do armazenamento local.
  Future<void> _carregarItensDisponiveis() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? listaSalva = prefs.getStringList('itensDisponiveis');
    if (listaSalva != null && listaSalva.isNotEmpty) {
      setState(() {
        _itensDisponiveis = listaSalva;
        _itemSelecionado = _itensDisponiveis.first;
      });
    }
  }

  // Função para salvar os itens no armazenamento local.
  Future<void> _salvarItensDisponiveis() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('itensDisponiveis', _itensDisponiveis);
  }

  // Função para carregar a lista de compras atual do armazenamento local.
  Future<void> _carregarItensComprados() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? listaSalva = prefs.getStringList('itensComprados');
    if (listaSalva != null && listaSalva.isNotEmpty) {
      setState(() {
        for (var itemString in listaSalva) {
          final partes = itemString.split(':');
          if (partes.length == 3) {
            final item = partes[0];
            final comprado = partes[1] == 'true';
            final quantidade = int.parse(partes[2]);
            _itensComprados[item] = {'comprado': comprado, 'quantidade': quantidade};
          }
        }
      });
    }
  }

  // Função para salvar a lista de compras atual no armazenamento local.
  Future<void> _salvarItensComprados() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> listaParaSalvar = _itensComprados.entries.map((e) => '${e.key}:${e.value['comprado']}:${e.value['quantidade']}').toList();
    await prefs.setStringList('itensComprados', listaParaSalvar);
  }

  // Função para remover um item da lista.
  void _removerItem(String item) {
    setState(() {
      _itensComprados.remove(item);
    });
    _salvarItensComprados();
  }

  // Função para limpar a lista, mas apenas desmarcando os itens.
  void _limparLista() {
    if (_contarItensFaltantes == 0) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Limpar Lista'),
            content: Text('Tem certeza de que deseja desmarcar todos os itens da lista?'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _itensComprados.forEach((key, value) {
                      _itensComprados[key]!['comprado'] = false;
                    });
                  });
                  _salvarItensComprados();
                  Navigator.of(context).pop();
                },
                child: Text('Confirmar'),
              ),
            ],
          );
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Faltam itens para comprar!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // Função que retorna a contagem de itens não comprados.
  int get _contarItensFaltantes {
    return _itensComprados.values.where((item) => item['comprado'] == false).length;
  }

  @override
  Widget build(BuildContext context) {
    final List<String> chavesItens = _itensComprados.keys.toList();
    if (_ordenarPorNome) {
      chavesItens.sort();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Lista de Compras',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: Text(
                'Faltam: $_contarItensFaltantes',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () async {
              final novoItem = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AddCustomItemScreen()),
              );
              if (novoItem != null && novoItem.isNotEmpty) {
                setState(() {
                  if (!_itensDisponiveis.contains(novoItem)) {
                    _itensDisponiveis.add(novoItem);
                    _salvarItensDisponiveis();
                  }
                  if (!_itensComprados.containsKey(novoItem)) {
                    _itensComprados[novoItem] = {'comprado': false, 'quantidade': 1};
                  }
                  _itemSelecionado = novoItem;
                });
                _salvarItensComprados();
              }
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _itemSelecionado,
                    items: _itensDisponiveis.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _itemSelecionado = newValue;
                        if (newValue != null && !_itensComprados.containsKey(newValue)) {
                          _itensComprados[newValue] = {'comprado': false, 'quantidade': 1};
                          _salvarItensComprados();
                        }
                      });
                    },
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _ordenarPorNome = !_ordenarPorNome;
                    });
                  },
                  child: Text(_ordenarPorNome ? 'Desordenar' : 'Ordenar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _ordenarPorNome ? Colors.green : Colors.blueGrey,
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _limparLista,
                  child: Text('Limpar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: chavesItens.length,
              padding: EdgeInsets.all(8),
              itemBuilder: (BuildContext context, int i) {
                String key = chavesItens[i];
                return _buildRow(key, _itensComprados[key]!['comprado'], _itensComprados[key]!['quantidade']);
              },
            ),
          ),
        ],
      ),
    );
  }

  // Função que monta uma linha da lista
  Widget _buildRow(String item, bool isSelected, int quantidade) {
    return Card(
      color: isSelected ? Colors.teal[200] : Colors.teal[50],
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 16.0),
        dense: true,
        title: Text(
          item,
          style: TextStyle(
            fontSize: 16.0,
            decoration: isSelected ? TextDecoration.lineThrough : TextDecoration.none,
            color: isSelected ? Colors.grey[700] : Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Botões para aumentar e diminuir a quantidade
            IconButton(
              icon: Icon(Icons.remove, size: 20),
              color: Colors.red[400],
              onPressed: () {
                if (quantidade > 1 && !isSelected) {
                  setState(() {
                    _itensComprados[item]!['quantidade'] = quantidade - 1;
                  });
                  _salvarItensComprados();
                }
              },
            ),
            SizedBox(width: 4),
            Text(
              '$quantidade',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 4),
            IconButton(
              icon: Icon(Icons.add, size: 20),
              color: Colors.green[400],
              onPressed: () {
                if (!isSelected) {
                  setState(() {
                    _itensComprados[item]!['quantidade'] = quantidade + 1;
                  });
                  _salvarItensComprados();
                }
              },
            ),
            SizedBox(width: 8),
            IconButton(
              icon: Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                color: isSelected ? Colors.teal[700] : Colors.grey,
                size: 20,
              ),
              onPressed: () {
                if (!isSelected) {
                  setState(() {
                    _itensComprados[item]!['comprado'] = true;
                  });
                  _salvarItensComprados();
                }
              },
            ),
            SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.delete),
              color: Colors.red[400],
              iconSize: 20,
              onPressed: () {
                if (isSelected) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Item já foi comprado e não pode ser excluído.'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                } else {
                  _removerItem(item);
                }
              },
            ),
          ],
        ),
        // Removido onTap do ListTile para evitar toques acidentais em toda a extensão do card.
      ),
    );
  }
}

// Nova tela para adicionar itens personalizados.
class AddCustomItemScreen extends StatefulWidget {
  const AddCustomItemScreen({super.key});

  @override
  State createState() => _AddCustomItemScreenState();
}

class _AddCustomItemScreenState extends State<AddCustomItemScreen> {
  final TextEditingController _tcNovoItem = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Adicionar Novo Item'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _tcNovoItem,
              decoration: InputDecoration(
                hintText: 'Digite um novo item...',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(_tcNovoItem.text);
              },
              child: Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tcNovoItem.dispose();
    super.dispose();
  }
}
