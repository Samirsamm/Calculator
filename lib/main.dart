import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// ─── Ponto de entrada do app ───────────────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const CalculadoraPage(),
    );
  }
}

// ─── Tela principal ────────────────────────────────────────────────────────
class CalculadoraPage extends StatefulWidget {
  const CalculadoraPage({super.key});

  @override
  State<CalculadoraPage> createState() => _CalculadoraPageState();
}

class _CalculadoraPageState extends State<CalculadoraPage> {

  String display = '0';       // o que aparece no visor
  double primeiroNum = 0;     // número digitado antes do operador
  String operador = '';       // qual operação está aguardando (+, -, ×, ÷)
  bool esperandoSegundoNum = false; // flag: usuário acabou de apertar um op.

  // ── Layout dos botões ─────

  final List<List<String>> botoes = const [
    ['AC', '+/-', '%', '÷'],
    ['7',  '8',   '9', '×'],
    ['4',  '5',   '6', '-'],
    ['1',  '2',   '3', '+'],
    ['0',         '.', '='],
  ];

  // ── Cores ────────

  static const Color corFundo        = Color(0xFF1C1C1E);
  static const Color corBotaoNum     = Color(0xFF3A3A3C);
  static const Color corBotaoOp      = Color(0xFFFF9F0A);
  static const Color corBotaoAcao    = Color(0xFF636366);
  static const Color corTextoEscuro  = Colors.black;
  static const Color corTextoClaro   = Colors.white;

  // ── Lógica principal ────────

  void onBotaoPressionado(String valor) {
    

    if (valor == 'AC') {
      _limpar();
      return;
    }

    if (valor == '+/-') {
      _inverterSinal();
      return;
    }

    if (valor == '%') {
      _porcentagem();
      return;
    }

    if ('÷×-+'.contains(valor)) {
      _guardarOperador(valor);
      return;
    }

    if (valor == '=') {
      _calcular();
      return;
    }

    // Se chegou aqui, é um dígito (0-9) ou ponto decimal
    _digitarNumero(valor);
  }

  void _digitarNumero(String digito) {
    // Evita dois pontos decimais no mesmo número
    if (digito == '.' && display.contains('.')) return;

    setState(() {
      if (display == '0' || esperandoSegundoNum) {
        // Começa um número novo
        display = digito == '.' ? '0.' : digito;
        esperandoSegundoNum = false;
      } else {
        // Acrescenta o dígito ao número atual (limite de 9 dígitos)
        if (display.length < 9) {
          display += digito;
        }
      }
    });
  }

  void _guardarOperador(String novoOp) {
    // Se já existe uma operação pendente, calcula antes de guardar a nova
    if (operador.isNotEmpty && !esperandoSegundoNum) {
      _calcular();
    }

    setState(() {
      primeiroNum = double.parse(display);
      operador = novoOp;
      esperandoSegundoNum = true;
    });
  }

  void _calcular() {
    if (operador.isEmpty) return;

    final double segundoNum = double.parse(display);
    double resultado;

    // A conta em si — cada operador tem sua conta
    switch (operador) {
      case '+':
        resultado = primeiroNum + segundoNum;
      case '-':
        resultado = primeiroNum - segundoNum;
      case '×':
        resultado = primeiroNum * segundoNum;
      case '÷':
        if (segundoNum == 0) {
          // Tratamento de erro: divisão por zero
          setState(() {
            display = 'Erro';
            operador = '';
            esperandoSegundoNum = false;
          });
          return;
        }
        resultado = primeiroNum / segundoNum;
      default:
        return;
    }

    setState(() {
      // Remove o ".0" quando o resultado for inteiro (ex: 6.0 → "6")
      display = _formatarResultado(resultado);
      operador = '';
      esperandoSegundoNum = false;
    });
  }

  void _limpar() {
    setState(() {
      display = '0';
      primeiroNum = 0;
      operador = '';
      esperandoSegundoNum = false;
    });
  }

  void _inverterSinal() {
    setState(() {
      final double valor = double.parse(display);
      display = _formatarResultado(valor * -1);
    });
  }

  void _porcentagem() {
    setState(() {
      final double valor = double.parse(display);
      display = _formatarResultado(valor / 100);
    });
  }

  // Remove casas decimais desnecessárias: 6.0 → "6", 3.14 → "3.14"
  String _formatarResultado(double valor) {
    if (valor == valor.truncateToDouble()) {
      return valor.toInt().toString();
    }
    // Limita a 6 casas decimais para não estourar o visor
    return double.parse(valor.toStringAsFixed(3)).toString();
  }

  // ── Helpers visuais ──────────────────────────────────────────────────────

  Color _corDoBotao(String texto) {
    if (texto == 'AC' || texto == '+/-' || texto == '%') return corBotaoAcao;
    if ('÷×-+='.contains(texto)) return corBotaoOp;
    return corBotaoNum;
  }

  Color _corTextoDoBotao(String texto) {
    if ('÷×-+='.contains(texto)) return corTextoClaro;
    return corTextoClaro;
  }

  // ── Interface ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: corFundo,
      body: SafeArea(
        child: Column(
          children: [
            // Visor
            Expanded(
              child: _buildDisplay(),
            ),

            // Teclado
            _buildTeclado(),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplay() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      alignment: Alignment.bottomRight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Mostra o operador e primeiro número acima (como calculadoras reais)
          if (operador.isNotEmpty)
            Text(
              '${_formatarResultado(primeiroNum)} $operador',
              style: const TextStyle(
                fontSize: 24,
                color: Colors.white38,
              ),
            ),

          // Número principal
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              display,
              style: const TextStyle(
                fontSize: 72,
                fontWeight: FontWeight.w300,
                color: corTextoClaro,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeclado() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: botoes.map((linha) => _buildLinha(linha)).toList(),
      ),
    );
  }

  Widget _buildLinha(List<String> linha) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: linha.map((texto) {
          // O botão "0" ocupa 2 colunas
          final bool eZero = texto == '0';
          return Expanded(
            flex: eZero ? 2 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _buildBotao(texto, largoDuplo: eZero),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBotao(String texto, {bool largoDuplo = false}) {
    final bool operadorAtivo = texto == operador;

    return GestureDetector(
      onTap: () => onBotaoPressionado(texto),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        height: 85,
        decoration: BoxDecoration(
          // Inverte as cores quando o operador está ativo (selecionado)
          color: operadorAtivo ? corTextoClaro : _corDoBotao(texto),
          borderRadius: BorderRadius.circular(largoDuplo ? 40 : 40),
        ),
        alignment: largoDuplo ? Alignment.centerLeft : Alignment.center,
        padding: largoDuplo
            ? const EdgeInsets.only(left: 28)
            : EdgeInsets.zero,
        child: Text(
          texto,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w400,
            color: operadorAtivo ? _corDoBotao(texto) : _corTextoDoBotao(texto),
          ),
        ),
      ),
    );
  }
}