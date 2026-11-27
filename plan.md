# Plano — Pousada Vento Leste

## Implementação

Aplicação Web responsiva em português para gerir quartos e as reservas vinculadas. O escopo é o cenário 5 da proposta N695: CRUD completo das duas entidades, telas de lista e formulários, capacidade por quarto, datas de entrada/saída e prevenção de períodos sobrepostos. O banco MySQL gerenciado é a persistência durável; a relação reserva–quarto será representada por chave estrangeira. A stack disponível no projeto é React + TypeScript no cliente, Express + TypeScript no servidor, tRPC para o serviço interno e Drizzle ORM para MySQL. Como o modelo de entrega pede exemplos compreensíveis de requisição e resposta, os procedimentos terão nomes e contratos documentados, além de acesso pela interface.

A camada de dados conterá tabelas `rooms` e `reservations`, funções de consulta e mutação em módulo próprio e migração versionada. O serviço validará cada escrita; ao criar ou atualizar reserva, verificará campos, intervalo temporal, capacidade e conflitos para o mesmo quarto. Intervalos são tratados como [entrada, saída): saída no mesmo instante da entrada de outra reserva não conflita. A edição ignora o próprio identificador na busca de conflito. A exclusão de quarto com reservas será recusada com mensagem clara, evitando perda implícita de registros. A interface fará validação amigável e exibirá erros do serviço sem esconder a causa.

As telas serão a lista de quartos, formulário de criação/edição de quarto, reservas de um quarto e formulário de criação/edição de reserva. A aplicação inicia com estado vazio; não se criarão registros presumidos como reais. Categorias Standard, Deluxe e Superior e comodidades citadas no site serão opções exemplificativas editáveis, identificadas como inspiração, sem afirmar afiliação com a pousada de Paracuru.

## Estrutura do projeto

- `client/src/pages/Home.tsx` e `client/src/index.css`: painel responsivo, formulários e identidade visual.
- `client/src/lib/trpc.ts`: cliente tRPC tipado da interface.
- `client/public/manus-routes.json`: manifesto das rotas de página.
- `server/pousada-router.ts` e `server/routers.ts`: procedimentos HTTP/tRPC próprios para quartos e reservas.
- `server/room-reservation-service.ts`: validações, regras de domínio e coordenação do serviço.
- `server/pousada-repository.ts`: operações MySQL/Drizzle, incluindo transações de gravação de reservas.
- `server/db.ts`: conexão gerenciada com MySQL.
- `drizzle/schema.ts` e `drizzle/`: entidades relacionais, migrações e snapshots.
- `plan.md` e `TODO.md`: decisões e acompanhamento dos resultados.

## Direção visual

Três estilos possíveis: **painel costeiro editorial**, gestão clara com acentos azul-marinho e areia (0,08); **boutique tropical ilustrada**, formas orgânicas e cores vibrantes (0,05); **administração corporativa neutra**, foco em tabelas compactas (0,03). Escolha: painel costeiro editorial, inspirado apenas na comunicação acolhedora e praiana observada no site de referência.

- **Movimento de design:** editorial costeiro contemporâneo, funcional como uma agenda de hospedagem.
- **Princípios:** leitura imediata; informação de disponibilidade priorizada; controles simples para equipe pequena; coerência entre lista, formulário e detalhes.
- **Filosofia de cores:** azul profundo para confiança e ações, areia clara para acolhimento, verde de folhagem como sinal de disponibilidade, coral discreto para conflitos e erros.
- **Layout:** navegação lateral compacta e área de trabalho assimétrica, com faixa de contexto para os oito quartos e conteúdo principal em listas arejadas; no celular, navegação superior e cartões em coluna.
- **Elementos de assinatura:** pequenos marcadores de maré/período na linha do calendário; cartões de quarto com selo de capacidade; etiquetas de status em tons suaves.
- **Interação:** ações destrutivas sempre confirmadas; seleção de datas comunica o período e erros junto ao campo; sucesso confirma a alteração e atualiza os dados sem recarregar.
- **Animação:** transições breves de 150–220 ms em menus, abas e confirmações; sem movimento decorativo contínuo; respeitar `prefers-reduced-motion`.
- **Tipografia:** system sans legível para interface, títulos com serif editorial discreta; hierarquia em títulos, contexto e metadados, com contraste suficiente.
- **Essência da marca:** “uma agenda simples para cada quarto e cada chegada”; acolhedora, organizada e confiável.
- **Voz:** direta, humana e calma. Exemplos: “Sua próxima chegada está organizada.” “Este período já está reservado para este quarto.”
- **Marca/wordmark:** nome em tipografia editorial acompanhado por símbolo geométrico de janela/onda, sem reproduzir o logotipo da pousada de referência.
- **Cor de marca:** azul oceano profundo.

## Publicação e documentação

Usar o servidor e banco do projeto gerenciado, cumprir `/api/health` e preparar build/deploy com o Dockerfile já fornecido. A aplicação será iniciada em Preview para capturas reais; publicação só será informada como concluída depois de confirmação do processo da plataforma. Para o relatório acadêmico de 8–20 páginas, reproduzir os 13 tópicos do Modelo de Entrega na ordem, inserir capturas reais e links de arquivos para GitHub, declarar uso de IA e deixar campos de equipe/matrículas e repositório da equipe para preenchimento pelo grupo. A disciplina exige repositório público próprio e submissão por cada membro no AVA; esta preparação não substitui essas ações.
