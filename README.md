# Gestão de quartos e reservas — Pousada Vento Leste

Aplicação Web para o **Cenário 5 — Pousada familiar** da atividade N695 da Universidade de Fortaleza. Administra quartos e reservas relacionadas, persistindo os dados em MySQL.

## Funcionalidades

- CRUD de quartos, com identificação única, categoria, capacidade e comodidades.
- Limite de oito quartos, conforme o cenário acadêmico.
- CRUD de reservas vinculadas a um quarto e lista por acomodação.
- Bloqueio de saída igual ou anterior à entrada.
- Bloqueio de quantidade de hóspedes acima da capacidade.
- Bloqueio de datas sobrepostas no mesmo quarto. O intervalo usa entrada inclusiva e saída exclusiva, permitindo que a próxima reserva comece no dia da saída anterior.
- Gravações de reservas serializadas por quarto com transação MySQL e bloqueio `FOR UPDATE`, antes de reconsultar conflitos.
- Bloqueio da exclusão de quartos com reservas vinculadas.
- Formulários responsivos, mensagens de validação e confirmação de exclusão.

A base foi deixada sem dados artificiais. Standard, Deluxe e Superior e as comodidades sugeridas são exemplos editáveis inspirados no site público de referência; não indicam afiliação com a Pousada Oasis Paracuru.

## Arquitetura

- `client/src/pages/Home.tsx`: painel, navegação, formulários e feedback de interface.
- `server/pousada-router.ts`: procedimentos do serviço Web tRPC.
- `server/room-reservation-service.ts`: regras de negócio e validações reutilizadas.
- `server/pousada-repository.ts`: consultas e operações de persistência.
- `drizzle/schema.ts`: modelo relacional de quartos e reservas.
- `drizzle/0001_natural_captain_flint.sql`: migração das tabelas.
- `client/public/manus-routes.json`: rotas da interface.
- `report/`: fonte Typst e evidências do relatório acadêmico.

## Contratos da API

Endpoint base: `/api/trpc` (tRPC HTTP com batch e JSON).

| Procedimento | Operação | Entrada principal |
|---|---|---|
| `pousada.rooms.list` | Listar quartos | sem entrada |
| `pousada.rooms.create` | Criar quarto | `roomNumber`, `category`, `capacity`, `amenities` |
| `pousada.rooms.update` | Atualizar quarto | campos de criação + `id` |
| `pousada.rooms.delete` | Excluir quarto | `id` |
| `pousada.reservations.list` | Listar reservas | `roomId` opcional |
| `pousada.reservations.create` | Criar reserva | `roomId`, `guestName`, `guestPhone`, `guests`, `checkIn`, `checkOut`, `notes` |
| `pousada.reservations.update` | Atualizar reserva | campos de criação + `id` |
| `pousada.reservations.delete` | Excluir reserva | `id` |

O cliente tipado em `client/src/lib/trpc.ts` abstrai o transporte e consome esses procedimentos.

## Stack e execução

React, TypeScript, Tailwind CSS, Express, tRPC, Drizzle ORM e MySQL gerenciado. O banco do projeto é compartilhado entre desenvolvimento e publicação; alterações de escrita no ambiente de teste também afetam os dados publicados.

```bash
pnpm install
pnpm db:migrate
pnpm dev
```

A aplicação lê `DATABASE_URL` do ambiente. O health check fica em `/api/health`. Para verificação estática, use `pnpm check`; para compilar, `pnpm build`.

## Entrega acadêmica e transparência

O PDF de entrega deve reproduzir os 13 tópicos do Modelo de Entrega, conter de 8 a 20 páginas, capturas e links para os arquivos do repositório, sem colar código-fonte. Antes de submeter, a equipe precisa preencher nomes completos, matrículas e turma; inserir o endereço do repositório público e o link final publicado; trocar marcadores pendentes por links reais dos arquivos GitHub; validar as considerações finais com a experiência da equipe; e cada integrante deve enviar o mesmo PDF no AVA.

**Uso de IA:** Manus AI foi utilizada como apoio na leitura do material, planejamento, implementação inicial, revisão e documentação. A equipe deve compreender e revisar o código entregue e declarar esse apoio de forma transparente.
