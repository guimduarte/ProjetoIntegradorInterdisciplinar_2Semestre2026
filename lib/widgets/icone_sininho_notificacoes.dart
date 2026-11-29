import 'package:flutter/material.dart';
import '../services/servico_notificacoes.dart';
import '../theme/tema_do_app.dart';

/// Widget do ícone de sininho para a barra superior com contador amarelo reativo
/// e menuzinho suspenso de notificações internas.
class IconeSininhoNotificacoes extends StatelessWidget {
  final bool ehInstituicao;

  const IconeSininhoNotificacoes({super.key, required this.ehInstituicao});

  void _exibirMenuNotificacoes(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return ListenableBuilder(
          listenable: ServicoNotificacoes.instancia,
          builder: (context, _) {
            final lista = ServicoNotificacoes.instancia
                .obterNotificacoes(ehInstituicao: ehInstituicao);
            final naoLidas = ServicoNotificacoes.instancia
                .obterQuantidadeNaoLidas(ehInstituicao: ehInstituicao);

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.5,
              minChildSize: 0.3,
              maxChildSize: 0.85,
              builder: (_, scrollController) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Notificações',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: CoresApp.textoPrimario,
                                ),
                              ),
                              if (naoLidas > 0) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: CoresApp.amareloSolidario,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '$naoLidas nova(s)',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: CoresApp.amareloEscuro,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (naoLidas > 0)
                            TextButton(
                              onPressed: () => ServicoNotificacoes.instancia
                                  .marcarTodasComoLidas(
                                      ehInstituicao: ehInstituicao),
                              child: const Text('Marcar todas como lidas',
                                  style: TextStyle(fontSize: 11)),
                            ),
                        ],
                      ),
                      const Divider(height: 16),
                      Expanded(
                        child: lista.isEmpty
                            ? const Center(
                                child: Text(
                                  'Nenhuma notificação por enquanto.',
                                  style: TextStyle(
                                      color: CoresApp.textoSecundario,
                                      fontSize: 13),
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                itemCount: lista.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final item = lista[index];
                                  return InkWell(
                                    onTap: () => ServicoNotificacoes.instancia
                                        .marcarComoLida(item.id),
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: item.lida
                                            ? CoresApp.branco
                                            : CoresApp.azulFundo,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: CoresApp.borda),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            item.lida
                                                ? Icons.notifications_none_rounded
                                                : Icons
                                                    .notifications_active_rounded,
                                            size: 18,
                                            color: item.lida
                                                ? CoresApp.textoSecundario
                                                : CoresApp.vermelhoAcao,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.titulo,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: item.lida
                                                        ? FontWeight.w600
                                                        : FontWeight.w700,
                                                    color: CoresApp.textoPrimario,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  item.mensagem,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color:
                                                        CoresApp.textoSecundario,
                                                    height: 1.3,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  item.tempo,
                                                  style: const TextStyle(
                                                    fontSize: 9,
                                                    color:
                                                        CoresApp.textoSecundario,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ServicoNotificacoes.instancia,
      builder: (context, _) {
        final naoLidas = ServicoNotificacoes.instancia
            .obterQuantidadeNaoLidas(ehInstituicao: ehInstituicao);

        return GestureDetector(
          onTap: () => _exibirMenuNotificacoes(context),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded,
                  color: CoresApp.branco),
              if (naoLidas > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: CoresApp.amareloSolidario,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$naoLidas',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: CoresApp.amareloEscuro,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
