import 'package:flutter/material.dart';
import '../../models/candidatura_de_servico.dart';
import '../../models/ordem_servico.dart';
import '../../services/gerenciador_sessao_usuario.dart';
import '../../services/servico_notificacoes.dart';
import '../../theme/tema_do_app.dart';
import '../../widgets/card_candidatura_de_operario.dart';
import '../../widgets/modal_avaliar_operario.dart';
import 'modal_controle_chamado.dart';

class InstituicaoTelaChamados extends StatefulWidget {
  const InstituicaoTelaChamados({super.key});

  @override
  State<InstituicaoTelaChamados> createState() =>
      _InstituicaoTelaChamadosState();
}

class _InstituicaoTelaChamadosState extends State<InstituicaoTelaChamados> {
  List<CandidaturaDeServico> _applications = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarCandidaturas();
  }

  Future<void> _carregarCandidaturas() async {
    setState(() => _carregando = true);

    final instituicao = GerenciadorSessaoUsuario.instancia.instituicaoAtual;

    final lista = await CandidaturaDeServico.buscarCandidaturasAWS(
      instituicaoId: instituicao.nome.isNotEmpty
          ? instituicao.nome
          : instituicao.emailInstitucional,
    );

    setState(() {
      _applications = lista;
      _carregando = false;
    });
  }

  Future<void> _decidir(
      CandidaturaDeServico a, StatusCandidatura status) async {
    final cancelandoAceite = a.status == StatusCandidatura.aceita &&
        status == StatusCandidatura.recusada;
    final acao = status == StatusCandidatura.aceita
        ? 'aceitar'
        : cancelandoAceite
            ? 'cancelar a aceitação de'
            : 'recusar';
    final confirmacao = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(
          cancelandoAceite
              ? 'Cancelar aceitação?'
              : 'Confirmar ${status == StatusCandidatura.aceita ? 'aceitação' : 'recusa'}?',
        ),
        content: Text(
          cancelandoAceite
              ? 'Deseja cancelar a aceitação de ${a.operarioNome} no serviço "${a.servicoTitulo}"?'
              : 'Deseja $acao a candidatura de ${a.operarioNome} para o serviço "${a.servicoTitulo}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Voltar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: Text(
              cancelandoAceite
                  ? 'Cancelar aceitação'
                  : status == StatusCandidatura.aceita
                      ? 'Aceitar'
                      : 'Recusar',
            ),
          ),
        ],
      ),
    );

    if (confirmacao != true || !mounted) return;

    final sucesso = await CandidaturaDeServico.atualizarStatusAWS(
      candidatura: a,
      novoStatus: status,
    );

    if (sucesso) {
      if (status == StatusCandidatura.aceita) {
        final inst = GerenciadorSessaoUsuario.instancia.instituicaoAtual;
        ServicoNotificacoes.instancia.adicionarNotificacao(
          titulo: 'Candidatura Aceita! 🎉',
          mensagem:
              'A instituição ${inst.nome} aceitou você para o serviço "${a.servicoTitulo}".',
          ehInstituicao: false,
        );
      }

      if (mounted) {
        setState(() => a.status = status);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              cancelandoAceite
                  ? 'Aceitação de ${a.operarioNome} cancelada.'
                  : status == StatusCandidatura.aceita
                      ? '${a.operarioNome} foi aceito para o serviço.'
                      : 'Candidatura de ${a.operarioNome} recusada.',
            ),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Erro ao registrar decisão. Tente novamente.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendentes = _applications
        .where((a) => a.status == StatusCandidatura.pendente)
        .toList();
    final aceitas = _applications
        .where((a) => a.status == StatusCandidatura.aceita)
        .toList();
    final concluidas = _applications
        .where((a) => a.status == StatusCandidatura.concluida)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Central de Chamados'),
        automaticallyImplyLeading: false,
      ),
      body: _carregando
          ? const Center(
              child: CircularProgressIndicator(color: CoresApp.vermelhoAcao),
            )
          : RefreshIndicator(
              onRefresh: _carregarCandidaturas,
              color: CoresApp.vermelhoAcao,
              child: _applications.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: const Center(
                            child: Text(
                              'Nenhum chamado ativo para esta instituição.',
                              style: TextStyle(
                                  color: CoresApp.textoSecundario,
                                  fontSize: 13),
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (pendentes.isNotEmpty) ...[
                          Text(
                            'Pendentes (${pendentes.length})',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 10),
                          ...pendentes.map((a) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: CardCandidaturaDeOperario(
                                  candidatura: a,
                                  onAceitar: () =>
                                      _decidir(a, StatusCandidatura.aceita),
                                  onRecusar: () =>
                                      _decidir(a, StatusCandidatura.recusada),
                                ),
                              )),
                        ],
                        if (aceitas.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Em Andamento / Aceitas (${aceitas.length})',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 10),
                          ...aceitas.map((a) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: CardCandidaturaDeOperario(
                                  candidatura: a,
                                  onAceitar: () {},
                                  onRecusar: () {},
                                  onCancelar: () =>
                                      _decidir(a, StatusCandidatura.recusada),
                                  onIniciarServico: () async {
                                    final confirmar = await showDialog<bool>(
                                      context: context,
                                      builder: (contexto) => AlertDialog(
                                        title: const Text('Iniciar serviço?'),
                                        content: Text(
                                          'Deseja iniciar a execução do serviço "${a.servicoTitulo}" com o operário "${a.operarioNome}"?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(contexto, false),
                                            child: const Text('Cancelar'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pop(contexto, true),
                                            child: const Text('Iniciar'),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirmar != true || !mounted) return;

                                    final horasEstimadasReal = a.awsService != null
                                        ? OrdemServico.fromAWS(a.awsService!).horasEstimadas
                                        : 4.0;

                                    ModalControleChamado.exibir(
                                      context,
                                      candidatura: a,
                                      horasEstimadas: horasEstimadasReal,
                                      onEncerrar: (horas, pontos) async {
                                        // Transiciona o status da candidatura e serviço na AWS para 'Concluído'
                                        await CandidaturaDeServico
                                            .atualizarStatusAWS(
                                          candidatura: a,
                                          novoStatus:
                                              StatusCandidatura.concluida,
                                        );
                                        _carregarCandidaturas();
                                      },
                                    );
                                  },
                                ),
                              )),
                        ],
                        if (concluidas.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Trabalhos Concluídos (${concluidas.length})',
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: CoresApp.azulConfianca),
                          ),
                          const SizedBox(height: 10),
                          ...concluidas.map((a) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: CardCandidaturaDeOperario(
                                  candidatura: a,
                                  onAceitar: () {},
                                  onRecusar: () {},
                                  onAvaliar: () {
                                    ModalAvaliarOperario.exibir(
                                      context,
                                      candidatura: a,
                                    );
                                  },
                                ),
                              )),
                        ],
                      ],
                    ),
            ),
    );
  }
}
