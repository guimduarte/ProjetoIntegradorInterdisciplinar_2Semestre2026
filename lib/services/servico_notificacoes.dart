import 'package:flutter/foundation.dart';

/// Modelo de item de notificação interna do aplicativo.
class NotificacaoItem {
  final String id;
  final String titulo;
  final String mensagem;
  final String tempo;
  final bool ehInstituicao;
  bool lida;

  NotificacaoItem({
    required this.id,
    required this.titulo,
    required this.mensagem,
    required this.tempo,
    required this.ehInstituicao,
    this.lida = false,
  });
}

/// Serviço gerenciador das notificações internas em tempo real do aplicativo.
class ServicoNotificacoes extends ChangeNotifier {
  ServicoNotificacoes._() {
    _carregarNotificacoesIniciais();
  }
  static final ServicoNotificacoes instancia = ServicoNotificacoes._();

  final List<NotificacaoItem> _notificacoes = [];

  /// Retorna as notificações do perfil ativo (Operário ou Instituição)
  List<NotificacaoItem> obterNotificacoes({required bool ehInstituicao}) {
    return _notificacoes.where((n) => n.ehInstituicao == ehInstituicao).toList();
  }

  /// Retorna a contagem exata de notificações pendentes/não lidas
  int obterQuantidadeNaoLidas({required bool ehInstituicao}) {
    return _notificacoes
        .where((n) => n.ehInstituicao == ehInstituicao && !n.lida)
        .length;
  }

  /// Marca uma notificação específica como lida
  void marcarComoLida(String id) {
    final idx = _notificacoes.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notificacoes[idx].lida = true;
      notifyListeners();
    }
  }

  /// Marca todas as notificações do perfil como lidas
  void marcarTodasComoLidas({required bool ehInstituicao}) {
    for (final n in _notificacoes) {
      if (n.ehInstituicao == ehInstituicao) {
        n.lida = true;
      }
    }
    notifyListeners();
  }

  /// Adiciona uma nova notificação em tempo real
  void adicionarNotificacao({
    required String titulo,
    required String mensagem,
    required bool ehInstituicao,
  }) {
    final nova = NotificacaoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: titulo,
      mensagem: mensagem,
      tempo: 'Agora',
      ehInstituicao: ehInstituicao,
      lida: false,
    );
    _notificacoes.insert(0, nova);
    notifyListeners();
  }

  void _carregarNotificacoesIniciais() {
    // Lista inicial vazia - será populada pelas interações em tempo real do aplicativo
  }
}
