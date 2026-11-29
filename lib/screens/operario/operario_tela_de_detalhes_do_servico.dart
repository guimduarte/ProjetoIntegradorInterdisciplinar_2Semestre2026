import 'package:flutter/material.dart';
import '../../models/candidatura_de_servico.dart';
import '../../models/nivel_experiencia.dart';
import '../../models/ordem_servico.dart';
import '../../services/gerenciador_sessao_usuario.dart';
import '../../services/servico_notificacoes.dart';
import '../shared/tela_visualizacao_perfil_instituicao.dart';
import '../../theme/tema_do_app.dart';
import '../../widgets/selo_de_complexidade.dart';

class OperarioTelaDeDetalhesDoServico extends StatefulWidget {
  final OrdemServico servico;

  const OperarioTelaDeDetalhesDoServico({super.key, required this.servico});

  @override
  State<OperarioTelaDeDetalhesDoServico> createState() =>
      _OperarioTelaDeDetalhesDoServicoState();
}

class _OperarioTelaDeDetalhesDoServicoState
    extends State<OperarioTelaDeDetalhesDoServico> {
  bool _candidatado = false;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _verificarCandidaturaExistente();
  }

  Future<void> _verificarCandidaturaExistente() async {
    final operario = GerenciadorSessaoUsuario.instancia.operarioAtual;
    if (operario.email.isNotEmpty) {
      final candidaturas = await CandidaturaDeServico.buscarCandidaturasAWS(
        operarioId: operario.email,
      );
      final jaCandidatou =
          candidaturas.any((c) => c.servicoId == widget.servico.id);
      if (jaCandidatou && mounted) {
        setState(() => _candidatado = true);
      }
    }
  }

  void _abrirPerfilInstituicao(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TelaVisualizacaoPerfilInstituicao(
          nomeOuEmailInstituicao: widget.servico.instituicaoNome,
        ),
      ),
    );
  }

  Future<void> _candidatar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Confirmar candidatura'),
        content: Text(
          'Deseja enviar sua candidatura para o serviço "${widget.servico.titulo}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: const Text('Enviar candidatura'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    setState(() => _enviando = true);

    final operario = GerenciadorSessaoUsuario.instancia.operarioAtual;

    final identificadorOperario =
        operario.email.isNotEmpty ? operario.email : operario.nome;

    final sucesso = await CandidaturaDeServico.criarCandidaturaAWS(
      servicoId: widget.servico.id,
      servicoTitulo: widget.servico.titulo,
      operarioId: identificadorOperario,
      operarioNome: operario.nome,
      operarioEmail: operario.email,
      operarioTelefone: operario.telefone,
      escopoPrincipal: widget.servico.escopo.texto,
      nivelExperiencia: operario.nivelExperiencia,
    );

    if (!mounted) return;
    setState(() => _enviando = false);

    if (sucesso) {
      ServicoNotificacoes.instancia.adicionarNotificacao(
        titulo: 'Nova Candidatura Recebida!',
        mensagem:
            'O operário ${operario.nome} enviou candidatura para "${widget.servico.titulo}".',
        ehInstituicao: true,
      );

      setState(() => _candidatado = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Candidatura enviada para ${widget.servico.instituicaoNome}. Você será notificado sobre a decisão.',
            ),
          ),
        );
        // Retorna 'true' para atualizar a tela anterior
        Navigator.pop(context, true);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao enviar candidatura. Tente novamente.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.servico;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do serviço')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: CoresApp.azulFundo,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(s.escopo.icone, color: CoresApp.azulClaro, size: 28),
            ),
            const SizedBox(height: 14),
            Text(
              s.titulo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: CoresApp.textoPrimario,
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: () => _abrirPerfilInstituicao(context),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.business_rounded,
                      size: 16,
                      color: CoresApp.azulConfianca,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      s.instituicaoNome,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: CoresApp.azulConfianca,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 10,
                      color: CoresApp.azulConfianca,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SeloDeComplexidade(
                  complexidade: s.complexidade,
                  showPoints: true,
                ),
                _tagIndicador(
                  Icons.place_outlined,
                  '${s.distanciaKm.toStringAsFixed(1)} km · ${s.instituicaoLocalizacao}',
                ),
                _tagIndicador(
                  Icons.schedule_rounded,
                  '~${s.horasEstimadas.toStringAsFixed(0)} horas estimadas',
                ),
                _tagIndicador(
                  Icons.groups_outlined,
                  '${s.candidatos} candidato(s)',
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Descrição',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              s.descricao,
              style: const TextStyle(
                fontSize: 13,
                color: CoresApp.textoSecundario,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Requisito de experiência',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              s.complexidade.nivelMinimoExigido.descricao,
              style: const TextStyle(
                fontSize: 13,
                color: CoresApp.textoSecundario,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    (_candidatado || _enviando || s.status != StatusServico.aberto)
                        ? null
                        : _candidatar,
                style: ElevatedButton.styleFrom(
                  disabledBackgroundColor: CoresApp.verdeSucesso,
                  disabledForegroundColor: CoresApp.branco,
                ),
                child: _enviando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        s.status == StatusServico.aceito
                            ? 'Serviço em andamento ✓'
                            : s.status == StatusServico.concluido
                                ? 'Serviço concluído ✓'
                                : _candidatado
                                    ? 'Candidatura enviada ✓'
                                    : 'Candidatar-se a este serviço',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tagIndicador(IconData icon, String texto) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: CoresApp.fundoTela,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: CoresApp.borda),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: CoresApp.textoSecundario),
          const SizedBox(width: 4),
          Text(
            texto,
            style: const TextStyle(
              fontSize: 11,
              color: CoresApp.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}
