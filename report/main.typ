#import "report-theme.typ": report-accent, report-theme

#show: report-theme.with(
  title: "Sistema Web de Gestão de Quartos e Reservas",
  author: "Equipe N695 — dados de identificação pendentes",
  rhythm: "report",
  running-header: true,
)
#set heading(numbering: none)

// Capa: tópico 1 do modelo obrigatório
#page(margin: (top: 1.7cm, bottom: 1.7cm, x: 2.2cm), numbering: none, header: none)[
  #set par(first-line-indent: 0em, justify: false)
  #align(center)[
    #image("evidence/brand-mark.svg", width: 1.8cm)
    #v(0.55cm)
    #text(size: 12pt, weight: "bold", fill: report-accent)[UNIVERSIDADE DE FORTALEZA]
    #v(0.15cm)
    #text(size: 10pt, fill: luma(90))[CENTRO DE CIÊNCIAS TECNOLÓGICAS]
    #v(0.35cm)
    #text(size: 10pt, weight: "bold")[N695 — Desenvolvimento de Plataformas Web]
    #v(1.2cm)
    #line(length: 22%, stroke: 1pt + report-accent)
    #v(0.6cm)
    #text(size: 24pt, weight: "bold", fill: report-accent)[Sistema Web de Gestão de Quartos e Reservas]
    #v(0.25cm)
    #text(size: 13pt, fill: luma(80))[Cenário 5 — Pousada familiar]
    #v(0.2cm)
    #text(size: 10pt)[Modelo de entrega da atividade acadêmica]
  ]
  #v(0.75cm)
  #text(size: 11pt, weight: "bold", fill: report-accent)[1. Identificação — integrantes da equipe]
  #v(0.2cm)
  #table(
    columns: (1fr, 0.46fr),
    inset: 7pt,
    stroke: 0.5pt + luma(205),
    fill: (x, y) => if y == 0 { luma(245) } else { white },
    [*Nome completo*], [*Matrícula*],
    [PREENCHER — integrante 1], [PREENCHER],
    [PREENCHER — integrante 2], [PREENCHER],
    [PREENCHER — integrante 3], [PREENCHER],
    [PREENCHER — integrante 4], [PREENCHER],
    [PREENCHER — integrante 5, se houver], [PREENCHER / N.A.],
    [PREENCHER — integrante 6, se houver], [PREENCHER / N.A.],
  )
  #v(0.3cm)
  #text(size: 10pt)[Turma: #text(fill: report-accent)[PREENCHER]]
  #v(0.5cm)
  #align(center)[#text(size: 9pt, fill: luma(100))[Fortaleza — CE · 2026.2]]
]

#pagebreak()
= 2. Links de acesso

*Repositório público no GitHub:* #text(fill: report-accent)[PENDENTE — equipe deve informar/criar o endereço do repositório público.]

*Aplicação publicada:* #text(fill: report-accent)[PENDENTE — inserir URL pública após publicação confirmada.]

O endereço de Preview usado durante o desenvolvimento é temporário e não substitui o link publicado exigido na entrega. O projeto já possui serviço Web e banco configurados; a aplicação só deve ser indicada como publicada após confirmação do deploy.

= 3. Cenário escolhido e justificativa

A equipe escolheu o *Cenário 5 — Pousada familiar*. O enunciado descreve uma pousada com oito quartos que controla reservas por telefone e agenda, situação que pode produzir duas reservas para o mesmo quarto no mesmo período. Um sistema com cadastro de quartos, agenda por acomodação e validação de intervalos reduz esse risco e torna a consulta à disponibilidade mais clara.

Como referência de negócio e linguagem visual, foi consultado o site da Pousada Oasis Paracuru, que apresenta categorias Standard, Deluxe e Superior e informa comodidades como Wi-Fi, ar-condicionado, café da manhã, piscina e jardim com redes [1]. A aplicação acadêmica usa essas categorias e itens somente como exemplos editáveis. Ela representa o cenário fictício Pousada Vento Leste do enunciado e não afirma qualquer vínculo com a empresa do site.

#pagebreak()
= 4. Visão geral da solução

A aplicação permite cadastrar e editar *Quartos*, informando identificação, categoria, capacidade e comodidades. Cada *Reserva* pertence a um único quarto e registra nome do hóspede, contato opcional, quantidade de hóspedes, datas de entrada e saída e observações opcionais. Um quarto pode ter várias reservas em períodos distintos. A exclusão de um quarto com reservas é bloqueada para preservar a relação entre as entidades.

A tela inicial resume quartos, capacidade e próximas chegadas. Ao selecionar um quarto, a equipe visualiza sua agenda e pode criar, editar ou excluir uma reserva. A base inicia sem registros para que a equipe cadastre os dados reais, evitando exemplos inventados apresentados como dados da pousada.

= 5. Ferramentas e stack utilizadas

O cliente usa *React e TypeScript*, com interface responsiva e formulários. A comunicação ocorre por *tRPC sobre HTTP* com serialização JSON. O servidor usa *Express e TypeScript*. A persistência é um banco de dados *MySQL gerenciado*, acessado com Drizzle ORM; o esquema e a migração definem a relação entre quarto e reserva. O projeto é executado e preparado para publicação na infraestrutura Manus WebDev.

No código, as camadas são `client/src/pages` e componentes de interface; `server/pousada-router.ts` para a superfície do serviço e `server/room-reservation-service.ts` para regras de negócio; `server/pousada-repository.ts` para consultas e escrita no banco; e `drizzle/schema.ts` com migrações para o modelo de dados. A migração inicial das entidades foi aplicada e a listagem de quartos respondeu com sucesso no ambiente de desenvolvimento.

#pagebreak()
= 6. Interface

A interface foi organizada para consulta rápida: painel geral, cartões de quarto, busca e ações contextuais. O formulário de quarto exige identificação, categoria e capacidade, e oferece comodidades opcionais. A tela de reserva fica vinculada ao quarto selecionado e solicita hóspede, período e quantidade de pessoas. As imagens abaixo são capturas reais da aplicação em Preview em 03/11/2026; a base estava vazia no momento da captura.

#figure(
  image("evidence/dashboard-desktop.png", width: 100%),
  caption: [Painel geral em viewport desktop.],
)

A interface também foi verificada em viewport móvel, mantendo ações essenciais e leitura das acomodações em uma coluna. A captura do formulário registra o cadastro sem persistir informação fictícia.

#pagebreak()
#align(center)[
  #image("evidence/dashboard-mobile.png", height: 11.3cm, fit: "contain")
  #v(0.2cm)
  #text(size: 9pt, fill: luma(90))[Painel em viewport móvel.]
]
#v(0.55cm)
#figure(
  image("evidence/room-form.png", width: 88%),
  caption: [Formulário de cadastro de quarto. Campos e opções são demonstrados sem salvar dados.],
)

= 7. Serviço Web

O serviço próprio oferece consultas e mutações tipadas. A interface usa estes procedimentos tRPC, servidos em `/api/trpc`:

- *Quartos:* `pousada.rooms.list` (listar), `pousada.rooms.create` (criar), `pousada.rooms.update` (atualizar) e `pousada.rooms.delete` (excluir).
- *Reservas:* `pousada.reservations.list` (listar todas ou filtrar por `roomId`), `pousada.reservations.create`, `pousada.reservations.update` e `pousada.reservations.delete`.

A consulta GET de listagem foi executada no ambiente de desenvolvimento e retornou HTTP 200 com a base inicialmente vazia:

```text
GET /api/trpc/pousada.rooms.list?batch=1&input=%7B%7D
HTTP 200
[{"result":{"data":{"json":[]}}}]
```

Uma tentativa POST com identificação e categoria vazias e capacidade zero foi recusada antes de qualquer escrita, com HTTP 400 (`BAD_REQUEST`). O excerto abaixo resume os campos apontados pela resposta:

```text
POST /api/trpc/pousada.rooms.create?batch=1
Content-Type: application/json
{"0":{"json":{"roomNumber":"","category":"","capacity":0,"amenities":""}}}
HTTP 400 · BAD_REQUEST
roomNumber: A identificação do quarto é obrigatória.
category: A categoria é obrigatória.
capacity: A capacidade deve ser maior que zero.
```

A implementação e os contratos podem ser consultados no repositório quando o link GitHub for adicionado: `server/pousada-router.ts`, `server/room-reservation-service.ts` e `server/pousada-repository.ts`.

#figure(
  image("evidence/api-requests.png", width: 88%),
  caption: [Captura real do Preview: listagem HTTP 200 e cadastro HTTP 400 com erros de validação retornados pelo serviço.],
)

#pagebreak()
= 8. Persistência dos dados

Os quartos são armazenados na tabela `rooms`. As reservas ficam na tabela `reservations` e possuem `roomId` como chave estrangeira para `rooms.id`, com exclusão restrita. Assim, cada reserva mantém sua associação e o banco impede apagar um quarto com registros dependentes. O acesso ao MySQL está isolado no repositório de dados e a migração versionada acompanha o esquema.

O banco é gerenciado pela plataforma e a aplicação o acessa por Drizzle ORM. Os arquivos para referência no GitHub são `drizzle/schema.ts`, `drizzle/0001_natural_captain_flint.sql` e `server/pousada-repository.ts`. O link do repositório permanece pendente até a equipe informar o endereço público.

= 9. Validação de entrada e tratamento de erros

O serviço verifica campos obrigatórios; capacidade inteira maior que zero; datas válidas; saída estritamente posterior à entrada; pelo menos um hóspede e quantidade não superior à capacidade do quarto. Também compara intervalos do mesmo quarto: há conflito quando a entrada existente é anterior à saída solicitada e a saída existente é posterior à entrada solicitada. Assim, a saída de uma reserva pode coincidir com a entrada seguinte sem sobreposição. Na edição, a própria reserva é excluída da busca de conflito.

A validação de disponibilidade e capacidade é aplicada novamente no servidor, não apenas no formulário. A gravação ocorre em transação: o servidor bloqueia a linha do quarto com `FOR UPDATE`, reconsulta conflitos e só então persiste; isso serializa as gravações concorrentes para o mesmo quarto. A tela mostra mensagens legíveis; a exclusão de quarto com reservas vinculadas é recusada. Em validação de datas, a resposta foi: “A data de saída deve ser posterior à data de entrada.”

#figure(
  image("evidence/room-validation.png", width: 77%),
  caption: [Mensagem real da interface ao tentar cadastrar quarto com identificação em branco. A ação foi interrompida no cliente e não gravou no banco.],
)

#pagebreak()
= 10. Técnicas de clean code aplicadas

- Nomes significativos: funções e tipos como `validateReservation`, `findReservationConflict`, `roomHasReservations` e `ReservationInput` descrevem a intenção. Link no GitHub: `server/room-reservation-service.ts` — *inserir URL do arquivo após conectar o repositório público*.

- Funções curtas e responsabilidade única: validadores de texto, data e quarto são funções separadas; o procedimento do serviço coordena validação e operações sem misturar a renderização da tela. Link: `server/room-reservation-service.ts` — *inserir URL*.

- Separação em camadas: componentes de tela consomem tRPC; `server/pousada-router.ts` define a API; `server/room-reservation-service.ts` reúne regras; `server/pousada-repository.ts` realiza acesso SQL; `drizzle/schema.ts` define persistência. Links: *inserir URLs dos arquivos no GitHub*.

- Ausência de duplicação de regra: verificações de datas e capacidade ficam centralizadas no serviço e são reutilizadas ao criar e editar; a interface apenas antecipa feedback ao usuário. Link: `server/room-reservation-service.ts` — *inserir URL*.

O código-fonte não foi colado neste documento; os links finais devem apontar para arquivos no repositório público da equipe.

#pagebreak()
= 11. Declaração de uso de IA generativa

Foi utilizada IA generativa (Manus AI) como apoio à leitura do enunciado e do site público de referência, ao planejamento da solução, à implementação inicial e revisão do código, à redação deste documento e à organização das evidências. O uso foi transparente e o código fica disponível no repositório para inspeção. Os integrantes devem revisar, compreender, testar e assumir responsabilidade pelo material antes da entrega, conforme a proposta da disciplina.

= 12. Considerações finais e aprendizados da equipe

*Texto-base para validação e ajuste pelos integrantes à experiência real da equipe:* o desenvolvimento evidencia a importância de representar corretamente a relação entre quarto e reserva e de concentrar no servidor regras que protegem a disponibilidade. A comparação de intervalos no formato entrada/saída evita conflitos e permite que uma nova estadia comece no dia da saída anterior. Também foi necessário organizar o projeto em camadas para facilitar explicação, manutenção e localização de cada responsabilidade. Uma limitação desta versão de trabalho é que as operações de gravação não foram exercitadas com dados artificiais, pois o banco gerenciado é compartilhado com o ambiente publicado. A equipe deve fazer sua própria revisão e completar testes autorizados antes da submissão.

= 13. Referências

[1] #link("https://www.pousadaparacuru.com.br/")[Pousada Oasis Paracuru — site oficial], incluindo páginas de quartos e comodidades. Consulta em 03 nov. 2026.

[2] UNIVERSIDADE DE FORTALEZA. *N695 — Desenvolvimento de Plataformas Web: Proposta de Atividade 2026.2*. Documento PDF fornecido pela equipe, especialmente o Cenário 5, a rubrica e o Modelo de Entrega.
