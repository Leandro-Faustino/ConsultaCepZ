<div align="center">

<img src="docs/assets/architecture.svg" alt="Arquitetura do ConsultaCepZ" width="100%" />

# ConsultaCEP

## Guia Passo a Passo de Implementacao em Delphi

![Delphi](https://img.shields.io/badge/Delphi-VCL-E62431?style=for-the-badge&logo=delphi&logoColor=white)
![Firebird](https://img.shields.io/badge/Firebird-Database-EE4000?style=for-the-badge)
![FireDAC](https://img.shields.io/badge/FireDAC-Persistence-0B7285?style=for-the-badge)
![DUnitX](https://img.shields.io/badge/DUnitX-Tests-12B76A?style=for-the-badge)
![Architecture](https://img.shields.io/badge/Architecture-Layered-7A5AF8?style=for-the-badge)

</div>

---

> **O que e este documento?**
>
> Um guia pratico e progressivo para construir do zero um sistema de consulta de CEP em Delphi. Cada etapa explica **por que** antes de mostrar **como**. Se voce entende o basico de Delphi, forms, units e componentes, consegue acompanhar.

---

## Indice

- [Estrutura de Pastas do Projeto](#estrutura-de-pastas-do-projeto)
- [Mapa Geral do Sistema](#mapa-geral-do-sistema)
- [Diagrama de Objetos](#diagrama-de-objetos)
- [O Problema que Vamos Resolver](#o-problema-que-vamos-resolver)
- [O que Vamos Construir](#o-que-vamos-construir)
- [Etapas de Implementacao](#etapas-de-implementacao)
- [Banco de Dados](#banco-de-dados)
- [Padroes Usados](#padroes-usados)
- [Resultados](#resultados)
- [Fluxograma das Camadas](#fluxograma-das-camadas)
- [O que Foi Usado Neste Projeto](#o-que-foi-usado-neste-projeto)

---

## Estrutura de Pastas do Projeto

Antes de qualquer codigo, veja como o projeto esta organizado no disco. Cada pasta agrupa arquivos por **responsabilidade**. Se voce precisa mexer na integracao com a API, vai direto em `Integration/`; se e coisa de banco, vai em `Persistence/`.

```text
ConsultaCEP/
|
+-- ConsultaCEP.dpr                              <- Ponto de entrada (composition root)
+-- ConsultaCEP.dproj                            <- Arquivo de projeto Delphi
+-- ConsultaCEP.res                              <- Recursos compilados
|
+-- Source/
|   |
|   +-- Bootstrap/
|   |   +-- App.Registration.pas                 <- Fiacao das dependencias
|   |
|   +-- Domain/
|   |   +-- ConsultaCEP.Interfaces.pas           <- Contratos do dominio
|   |   +-- ConsultaCEP.DTO.pas                  <- Records de dados
|   |
|   +-- Service/
|   |   +-- ConsultaCEP.Service.pas              <- Coordenacao do caso de uso
|   |
|   +-- Integration/
|   |   +-- ConsultaCEP.Gateway.ViaCEP.pas       <- Adapter ViaCEP
|   |   +-- ConsultaCEP.Gateway.BrasilAPI.pas    <- Adapter BrasilAPI
|   |
|   +-- Persistence/
|   |   +-- ConsultaCEP.Repository.FireDAC.pas   <- Repositorio FireDAC/Firebird
|   |
|   +-- UI/
|       +-- ConsultaCEP.View.Main.pas            <- Form principal VCL
|       +-- ConsultaCEP.View.Main.dfm            <- Layout visual do form
|
+-- Tests/
|   +-- ConsultaCEP.Tests.dpr                    <- Projeto de testes DUnitX
|   +-- ConsultaCEP.Tests.Service.pas            <- Testes do servico
|   +-- ConsultaCEP.Tests.Gateway.pas            <- Testes do adapter
|   +-- ConsultaCEP.Tests.Repository.pas         <- Testes do repositorio
|
+-- SQL/
    +-- ConsultaCEP.Firebird.ddl.sql             <- Script DDL do banco
```

### Por que essa organizacao?

| Pasta | O que contem | Regra |
|---|---|---|
| `Source/Domain/` | Interfaces + Records | **Zero dependencia externa**. Nao importa FireDAC, HTTP ou VCL. |
| `Source/Service/` | Logica de coordenacao | Depende so de `Domain/`. Nunca depende de UI ou infraestrutura concreta. |
| `Source/Integration/` | Adapters de API externa | Depende de `Domain/`, `System.Net.HttpClient` e `System.JSON`. |
| `Source/Persistence/` | Repositorio FireDAC | Depende de `Domain/` e `FireDAC.*`. |
| `Source/UI/` | Forms VCL | Depende de contratos do dominio. Nao conhece gateway nem repositorio concreto. |
| `Source/Bootstrap/` | Fiacao das dependencias | Unico lugar que conhece as implementacoes concretas. |
| `Tests/` | Testes automatizados | Roda sem abrir form, sem internet e sem banco nos testes unitarios. |
| `SQL/` | Scripts de banco | Arquivo independente, executado no Firebird antes de compilar. |

### O que cada pasta responde

| Se voce precisa... | Va em... |
|---|---|
| Trocar a API de CEP, ViaCEP para BrasilAPI | `Integration/` + ajuste no `Bootstrap/` |
| Trocar o banco, Firebird para PostgreSQL | `Persistence/` + ajuste no `Bootstrap/` |
| Adicionar campo na tela | `UI/` |
| Mudar regra de validacao do CEP | `Service/` |
| Adicionar campo ao DTO | `Domain/` |
| Entender os contratos sem ler implementacao | `Domain/Interfaces.pas` |
| Rodar os testes | `Tests/` |

---

## Mapa Geral do Sistema

Antes de mergulhar nas etapas, veja o mapa completo de como as pecas se encaixam.

### Leitura rapida

- **Interface**: contrato, ou seja, o que uma peca precisa saber fazer.
- **Classe**: implementacao concreta, quem faz o trabalho de verdade.
- **Record**: pacote de dados que circula entre as pecas, sem logica e sem `Free`.
- **Implementa**: a classe cumpre o contrato da interface.
- **Depende de**: a peca precisa da outra para funcionar, mas conhece apenas a interface.

### Camada de Contratos

| Interface | Metodos | Em portugues |
|---|---|---|
| `IGatewayEndereco` | `BuscarEndereco(CEP): TDadosEnderecoDTO` | Sei buscar endereco na internet. |
| `IRepositorioConsulta` | `Salvar(Consulta): Int64` | Sei guardar consultas no banco. |
| `IRepositorioConsulta` | `ListarTodos: TArray<TConsultaCEPRecord>` | Sei recuperar o historico. |
| `IConsultaCEPService` | `ConsultarCEP(CEP): TDadosEnderecoDTO` | Sei coordenar o fluxo completo. |
| `IConsultaCEPService` | `ObterHistorico: TArray<TConsultaCEPRecord>` | Sei devolver o historico para a tela. |

### Camada de Implementacoes

| Classe | Implementa | Depende de | Em portugues |
|---|---|---|---|
| `TViaCEPAdapter` | `IGatewayEndereco` | URL base | Chama a API ViaCEP via HTTP e converte JSON para record. |
| `TBrasilAPIAdapter` | `IGatewayEndereco` | URL base | Chama a BrasilAPI via HTTP e converte JSON para record. |
| `TRepositorioConsultaFireDAC` | `IRepositorioConsulta` | `TFDConnection` | Executa stored procedures no Firebird via FireDAC. |
| `TConsultaCEPService` | `IConsultaCEPService` | Gateway + Repositorio | Valida CEP, chama gateway, salva e devolve resultado. |
| `TFormMain` | Form VCL | `IConsultaCEPService` | Recebe input, exibe resultado e nao contem regra de negocio. |

### Quem conhece quem?

| Peca | Conhece | Nao sabe que existe |
|---|---|---|
| `TFormMain` | `IConsultaCEPService` | `TViaCEPAdapter`, `TRepositorioConsultaFireDAC` |
| `TConsultaCEPService` | `IGatewayEndereco`, `IRepositorioConsulta` | Form, FireDAC concreto, API concreta |
| `TViaCEPAdapter` | `THTTPClient`, `System.JSON` | Form, Service, Repositorio |
| `TRepositorioConsultaFireDAC` | `TFDConnection`, `TFDQuery` | Form, Service, Gateway |
| `App.Registration` | Todas as pecas | E a composition root |

### Heranca de classes

| Classe | Herda de | Por que |
|---|---|---|
| `TViaCEPAdapter` | `TInterfacedObject` | Contagem de referencia automatica via interface. |
| `TBrasilAPIAdapter` | `TInterfacedObject` | Mesmo motivo. |
| `TRepositorioConsultaFireDAC` | `TInterfacedObject` | Mesmo motivo. |
| `TConsultaCEPService` | `TInterfacedObject` | Mesmo motivo. |
| `TFormMain` | `TForm` | E um formulario visual VCL. |

### Pacotes de dados

| Record | Campos principais | Circula entre |
|---|---|---|
| `TDadosEnderecoDTO` | CEP, Logradouro, Bairro, Cidade, UF, Resultado, MensagemErro | Gateway -> Service -> Form |
| `TConsultaCEPRecord` | ID, CEP, DataHora, Resultado, Endereco, GatewayUsado | Service -> Repositorio -> Banco |
| `TResultadoConsulta` | `rcSucesso`, `rcCEPNaoEncontrado`, `rcErroAPI` | Usado nos DTOs e registros |

---

## Diagrama de Objetos

O diagrama de classes mostra o projeto. O diagrama de objetos mostra as pecas montadas e rodando, com dados reais.

### Cenario 1: Consulta com Sucesso

CEP: `89201000` -> Joinville

| Objeto | Classe | Estado |
|---|---|---|
| `FormMain` | `TFormMain` | CEP digitado e service injetado |
| `aService` | `TConsultaCEPService` | Gateway e repositorio configurados |
| `aViaCEP` | `TViaCEPAdapter` | URL base da ViaCEP |
| `aRepo` | `TRepositorioConsultaFireDAC` | Conexao Firebird ativa |

| Dado | Tipo | Valores |
|---|---|---|
| `DTO` | `TDadosEnderecoDTO` | CEP, endereco, cidade, UF e `rcSucesso` |
| `Consulta` | `TConsultaCEPRecord` | Registro de auditoria salvo com gateway usado |

| Passo | De | Para | O que acontece |
|---|---|---|---|
| 1 | Usuario | Form | Clica em Buscar |
| 2 | Form | Service | Chama a consulta |
| 3 | Service | Service | Valida formato |
| 4 | Service | Gateway | Busca endereco |
| 5 | Gateway | API ViaCEP | Executa HTTP GET |
| 6 | Gateway | Service | Retorna DTO |
| 7 | Service | Service | Monta record para persistencia |
| 8 | Service | Repositorio | Salva consulta |
| 9 | Repositorio | Firebird | Executa stored procedure |
| 10 | Service | Form | Devolve DTO para exibicao |

### Cenario 2: CEP Nao Encontrado

CEP: `99999999`

| Item | Sucesso | Nao encontrado |
|---|---|---|
| JSON da API | Endereco preenchido | `erro = true` |
| `DTO.Encontrado` | `True` | `False` |
| `DTO.Resultado` | `rcSucesso` | `rcCEPNaoEncontrado` |
| Tela | Mostra endereco | Mostra CEP nao encontrado |
| Salva no banco | Sim | Sim |

### Cenario 3: Erro de API

| Item | Sucesso | Erro de API |
|---|---|---|
| HTTP | Status 200 | Timeout ou indisponibilidade |
| Quem trata | Adapter | Service captura excecao |
| `DTO.Resultado` | `rcSucesso` | `rcErroAPI` |
| Salva no banco | Sim | Sim |
| Tela | Mostra endereco | Mostra servico temporariamente indisponivel |

> A excecao nao sobe para o form. O service trata, registra e devolve um DTO informativo.

---

## O Problema que Vamos Resolver

Imagine uma empresa que precisa de um sistema simples: o usuario digita um CEP, o sistema consulta uma API e mostra o endereco. Parece facil, mas existem exigencias reais:

| Exigencia | Por que |
|---|---|
| Salvar toda consulta | Auditoria e rastreabilidade |
| Funcionar quando a API cair | O sistema nao pode travar |
| Trocar API no futuro | ViaCEP pode sair do ar ou ser substituida |
| Ter testes automatizados | Evita descobrir bugs em producao |
| Separar regra da tela | Amanh a interface pode ser web, mobile ou servico |

Se tudo for colocado no `OnClick` do botao, vai funcionar hoje. Mas ficara dificil trocar API, testar, evoluir e manter.

---

## O que Vamos Construir

```text
+-----------------------------------------------------+
| CONSULTA CEP                                        |
|                                                     |
| CEP: [________] [Buscar]                            |
|                                                     |
| Logradouro: Rua XV de Novembro                      |
| Bairro:     Centro                                  |
| Cidade:     Joinville                               |
| UF:         SC                                      |
|                                                     |
| [Ver Historico]                                     |
|                                                     |
| CEP       Data/Hora     Cidade      Resultado       |
| 89201000  07/05 14:30   Joinville   SUCESSO         |
| 99999999  07/05 14:28   -           NAO_ENCONTRADO  |
| 01001000  07/05 14:25   Sao Paulo   SUCESSO         |
+-----------------------------------------------------+
```

### Atores e Fluxo

| Quem | Papel |
|---|---|
| Usuario | Digita o CEP e clica em Buscar |
| Sistema ConsultaCEP | Valida, consulta API, exibe resultado e salva historico |
| API ViaCEP | Recebe CEP e devolve endereco em JSON |
| Banco Firebird | Armazena historico de consultas |

### Quando o usuario clica em Buscar

| Passo | O que acontece | Quem faz |
|---|---|---|
| 1 | Usuario informa o CEP | Usuario |
| 2 | Sistema valida 8 digitos numericos | Service |
| 3 | Sistema chama API externa | Gateway |
| 4 | API devolve endereco | ViaCEP |
| 5 | Sistema exibe dados | Form |
| 6 | Sistema salva historico | Repositorio |

### Quando da errado

| Situacao | O que o sistema faz | Salva no banco |
|---|---|---|
| CEP invalido | Mostra mensagem de validacao | Nao |
| CEP nao encontrado | Mostra CEP nao encontrado | Sim |
| API fora do ar | Mostra servico indisponivel | Sim |

---

## Etapas de Implementacao

### Etapa 1: A Forma Errada

A forma mais comum de comecar e colocar validacao, HTTP, JSON, exibicao e SQL dentro do evento do botao. Isso funciona no primeiro momento, mas cria acoplamento alto.

| Problema | Consequencia |
|---|---|
| Regra de negocio no botao | Nao da para testar sem abrir form |
| HTTP acoplado ao form | Trocar API exige mexer na tela |
| SQL espalhado | Mudar banco vira trabalho de busca manual |
| Sem tratamento serio de erro | API fora do ar pode travar a aplicacao |
| Tudo na thread principal | Tela congela durante chamadas lentas |
| Teste isolado impossivel | Precisa de internet, banco e form |

### Etapa 2: Arquitetura em Camadas

| Camada | Papel | Regra |
|---|---|---|
| UI | Recebe input e exibe resultado | Nao cozinha a regra |
| Service | Coordena o caso de uso | Conhece contratos |
| Integration | Busca dados externos | Traduz API para DTO |
| Persistence | Guarda e recupera historico | Isola FireDAC/Firebird |
| Bootstrap | Monta as pecas | Unico ponto que conhece tudo |

### Etapa 3: Contratos

As interfaces definem o que cada peca precisa saber fazer. Assim, quem usa nao depende de uma classe concreta.

| Interface | Responsabilidade |
|---|---|
| `IGatewayEndereco` | Buscar endereco a partir de um CEP |
| `IRepositorioConsulta` | Salvar e listar consultas |
| `IConsultaCEPService` | Coordenar validacao, busca e persistencia |

### Etapa 4: Tipos de Dados

Os dados circulam por records simples.

| Tipo | Papel |
|---|---|
| `TResultadoConsulta` | Enum que representa sucesso, nao encontrado ou erro |
| `TDadosEnderecoDTO` | Dados vindos do gateway para o service e form |
| `TConsultaCEPRecord` | Registro usado para auditoria no banco |

### Etapa 5: Gateway

O gateway e um adapter: traduz HTTP/JSON da API externa para records Delphi usados internamente.

| Cenario | Resultado |
|---|---|
| Status 200 com endereco | `rcSucesso` |
| Status 200 com erro | `rcCEPNaoEncontrado` |
| Timeout ou falha | Tratado pelo service como `rcErroAPI` |
| HTTP 500 | `rcErroAPI` |

### Etapa 6: Repositorio

O repositorio conversa com o Firebird via FireDAC. Ele recebe um record de consulta, executa a stored procedure e devolve o ID gerado.

| Decisao | Beneficio |
|---|---|
| Conexao injetada | Facilita teste e reuso |
| Stored procedure | Centraliza regra de insert |
| Parametros nomeados | Evita SQL injection e melhora leitura |

### Etapa 7: Service

O service coordena o fluxo. Ele nao sabe exibir tela, nao sabe montar SQL e nao sabe detalhes de HTTP.

| Passo | Responsabilidade |
|---|---|
| 1 | Validar formato do CEP |
| 2 | Chamar gateway |
| 3 | Tratar erro externo |
| 4 | Converter DTO em record de persistencia |
| 5 | Salvar historico |
| 6 | Devolver resultado ao form |

### Etapa 8: Composition Root

O bootstrap e o ponto onde as pecas sao conectadas. Ele conhece implementacoes concretas, mas as demais camadas continuam dependendo de interfaces.

| Registro conceitual | Significado |
|---|---|
| Gateway -> ViaCEP | Quando precisar buscar endereco, usar ViaCEP |
| Repositorio -> FireDAC | Quando precisar salvar, usar Firebird |
| Service -> ConsultaCEPService | Quando a UI pedir service, entregar o caso de uso montado |

### Etapa 9: Form

O form recebe o CEP, chama o service e exibe o resultado. Ele nao possui regra de negocio.

| O form sabe | O form nao sabe |
|---|---|
| Que existe um service | Qual gateway esta ativo |
| Como exibir dados | Como a API funciona |
| Como mostrar mensagem | Como o banco esta conectado |
| Como atualizar grid | Como salvar historico |

### Etapa 10: Estrutura Final

| Pasta | Unit | Responsabilidade |
|---|---|---|
| `Source/Domain/` | Interfaces e DTOs | Contratos e dados |
| `Source/Service/` | Service | Caso de uso |
| `Source/Integration/` | Gateways | APIs externas |
| `Source/Persistence/` | Repositorio | FireDAC/Firebird |
| `Source/UI/` | Form | Tela |
| `Source/Bootstrap/` | Registration | Montagem |
| `Tests/` | Testes | Validacao automatizada |
| `SQL/` | DDL | Banco |

### Etapa 11: Testes com Mocks

| Teste | O que prova |
|---|---|
| CEP valido | Service chama gateway, recebe DTO, salva e retorna |
| CEP nao encontrado | Service salva resultado de nao encontrado |
| Erro de API | Service registra erro e devolve DTO informativo |
| CEP invalido | Service bloqueia fluxo antes de chamar dependencias |

| Sem separacao | Com separacao |
|---|---|
| Testar exige abrir form | Teste roda no console |
| Precisa de internet e banco | Usa mock/fake |
| Trocar API mexe no form | Trocar API mexe no adapter/bootstrap |
| SQL espalhado | SQL isolado no repositorio |

---

## Banco de Dados

O DDL cria tudo que o repositorio precisa: tabela, sequence, trigger, stored procedure e view.

### Tabela Principal

| Coluna | Tipo | Descricao |
|---|---|---|
| `ID` | `BIGINT` | Chave primaria gerada pelo banco |
| `CEP` | `CHAR(8)` | CEP consultado |
| `DATA_HORA` | `TIMESTAMP` | Momento da consulta |
| `RESULTADO` | `VARCHAR(20)` | Sucesso, nao encontrado ou erro |
| `LOGRADOURO` | `VARCHAR(200)` | Rua ou avenida |
| `BAIRRO` | `VARCHAR(100)` | Bairro |
| `CIDADE` | `VARCHAR(100)` | Municipio |
| `UF` | `CHAR(2)` | Estado |
| `COMPLEMENTO` | `VARCHAR(200)` | Complemento |
| `GATEWAY_USADO` | `VARCHAR(50)` | Adapter usado |

### Indices

| Indice | Coluna | Motivo |
|---|---|---|
| `IDX_CEP_CEP` | `CEP` | Busca por CEP |
| `IDX_CEP_DATAHORA` | `DATA_HORA` | Historico ordenado |
| `IDX_CEP_RESULTADO` | `RESULTADO` | Filtros por resultado |

### Gateways

| Campo | ViaCEP | BrasilAPI |
|---|---|---|
| `NOME` | `ViaCEP` | `BrasilAPI` |
| `CLASSE` | `TViaCEPAdapter` | `TBrasilAPIAdapter` |
| `URL_BASE` | `https://viacep.com.br/ws` | `https://brasilapi.com.br/api/cep/v1` |
| `ATIVO` | 1 | 0 |
| `PRIORIDADE` | 1 | 2 |

---

## Padroes Usados

| Padrao | Onde usamos | Que problema resolve |
|---|---|---|
| Interface | Gateway, repositorio e service | Desacopla uso e implementacao |
| Constructor Injection | Service | Declara dependencias explicitamente |
| Guard Clause | Construtores e validacoes | Falha rapida e clara |
| Adapter | ViaCEP e BrasilAPI | Traduz HTTP/JSON para dominio |
| Composition Root | Bootstrap | Centraliza a fiacao |
| DTO/Record | Dados entre camadas | Evita gerenciamento manual de memoria |
| Repository | FireDAC | Isola acesso a dados |
| Service Layer | Service | Coordena o caso de uso |

---

## Resultados

### Se a ViaCEP sair do ar

| Passo | O que fazer | Impacto |
|---|---|---|
| 1 | Usar BrasilAPI | Gateway alternativo ja existe |
| 2 | Ajustar bootstrap/configuracao | Mudanca localizada |
| 3 | Rodar testes | Service continua protegido por interface |

### Se o banco mudar

| Passo | O que fazer | Impacto |
|---|---|---|
| 1 | Criar novo repositorio | Nova implementacao de interface |
| 2 | Ajustar bootstrap | Service e UI nao mudam |

### Se a consulta for para uma thread

| Passo | O que fazer | Impacto |
|---|---|---|
| 1 | Envolver chamada do form em tarefa assincroma | Apenas UI muda |
| 2 | Atualizar labels com sincronizacao | Service permanece igual |

---

## Checklist Final

| # | Tarefa | Status |
|---|---|---|
| 1 | Instalar dependencias externas | Pronto para configurar |
| 2 | Criar banco Firebird | Script disponivel |
| 3 | Configurar conexao | Centralizada no bootstrap |
| 4 | Criar units do dominio | Estrutura definida |
| 5 | Criar gateways | ViaCEP e BrasilAPI |
| 6 | Criar repositorio | FireDAC/Firebird |
| 7 | Criar service | Caso de uso coordenado |
| 8 | Criar form | UI sem regra de negocio |
| 9 | Criar testes | DUnitX |
| 10 | Testar cenarios | Sucesso, nao encontrado, erro e invalido |

---

## Fluxograma das Camadas

```mermaid
flowchart TD
    U[Usuario digita CEP] --> UI[UI - TFormMain]
    UI --> S[Service - TConsultaCEPService]
    S --> G[Integration - Gateway]
    S --> R[Persistence - Repository]
    G --> API[API ViaCEP / BrasilAPI]
    R --> DB[Firebird]
    API --> G
    DB --> R
    G --> S
    R --> S
    S --> UI
    UI --> U

    classDef ui fill:#e0f2fe,stroke:#0284c7,color:#0f172a;
    classDef service fill:#ede9fe,stroke:#7c3aed,color:#0f172a;
    classDef infra fill:#dcfce7,stroke:#16a34a,color:#0f172a;
    classDef db fill:#ffedd5,stroke:#ea580c,color:#0f172a;

    class UI ui;
    class S service;
    class G,API infra;
    class R,DB db;
```

### Ordem de execucao

| Ordem | Camada | Classe | Acao |
|---|---|---|---|
| 1 | UI | `TFormMain` | Captura CEP |
| 2 | Service | `TConsultaCEPService` | Valida formato |
| 3 | Service | `TConsultaCEPService` | Chama gateway |
| 4 | Integration | `TViaCEPAdapter` | Faz HTTP e parse JSON |
| 5 | Service | `TConsultaCEPService` | Converte DTO |
| 6 | Persistence | `TRepositorioConsultaFireDAC` | Salva historico |
| 7 | Firebird | Banco | Gera ID |
| 8 | UI | `TFormMain` | Exibe resultado |

### Regra de ouro

```text
UI -> Service -> Integration/Persistence -> Foundation

Dependencias descem.
Dependencias nao sobem.
Integration nao conhece Persistence.
Persistence nao conhece Integration.
Service nao conhece UI.
```

---

## O que Foi Usado Neste Projeto

### Programacao Orientada a Objetos

| Conceito | Onde usamos | Para que |
|---|---|---|
| Heranca | Classes base e formulario | Reaproveitar comportamento |
| Polimorfismo | Gateways com mesma interface | Trocar API sem alterar service |
| Encapsulamento | Campos privados | Proteger detalhes internos |
| Abstracao | Interfaces | Separar o que faz do como faz |

### Interfaces

| Conceito | Onde usamos | Para que |
|---|---|---|
| Contratos | Gateway, repositorio e service | Garantir metodos comuns |
| GUID | Interfaces Delphi | Identificacao em runtime |
| `TInterfacedObject` | Implementacoes | Reference counting |
| Programar contra interface | Service | Facilitar troca e teste |

### Injecao de Dependencia

| Conceito | Onde usamos | Para que |
|---|---|---|
| Constructor Injection | Service | Dependencias explicitas |
| Property Injection | Form | Injetar service apos criar form |
| Composition Root | Bootstrap | Concentrar montagem |
| Container Spring4D | Projeto conceitual | Automatizar grafo de objetos |

### Records e Tipos de Valor

| Conceito | Onde usamos | Para que |
|---|---|---|
| DTOs | Dados de endereco e consulta | Circular dados entre camadas |
| Enum | Resultado da consulta | Restringir estados possiveis |
| Record helper | Conversao enum/string | Evitar repeticao |
| Factory method | Montagem de record | Centralizar criacao |

### FireDAC e Firebird

| Conceito | Onde usamos | Para que |
|---|---|---|
| Conexao FireDAC | Repositorio | Acessar Firebird |
| Stored Procedure | Insert de historico | Centralizar persistencia |
| Domains | Tipos do banco | Reuso e constraints |
| Trigger + Sequence | ID automatico | Geracao pelo banco |
| Parametros nomeados | SQL | Clareza e seguranca |

### HTTP e Integracao

| Conceito | Onde usamos | Para que |
|---|---|---|
| `THTTPClient` | Gateway | Requisicoes HTTP |
| Timeout | Gateway | Evitar espera infinita |
| JSON | Gateway | Converter resposta da API |
| Adapter | Gateways | Isolar protocolo externo |

### Tratamento de Erros

| Conceito | Onde usamos | Para que |
|---|---|---|
| `try..finally` | Recursos | Liberar objetos |
| `try..except` | Service | Converter falha externa em DTO |
| `EArgumentException` | Validacao | Sinalizar entrada invalida |
| Fail-fast | Construtores | Evitar erro tardio |

### Testes Automatizados

| Conceito | Onde usamos | Para que |
|---|---|---|
| DUnitX | Testes | Rodar no console |
| Mocks/Fakes | Service | Simular gateway e repositorio |
| Arrange/Act/Assert | Testes | Organizar cenario |
| Verify | Testes | Provar chamadas esperadas |

### Recursos Object Pascal

| Recurso | Onde usamos | Para que |
|---|---|---|
| Interfaces com GUID | Contratos | Tipagem e runtime |
| Records | DTOs | Value types |
| Generics | Arrays e mocks | Tipagem forte |
| Regex | Validacao CEP | Regra objetiva |
| Enums | Resultado | Estados controlados |

---

## UML - Diagrama de Sequencia da Consulta

O diagrama abaixo mostra a ordem real das chamadas quando o usuario digita um CEP e clica em **Buscar**.

```mermaid
sequenceDiagram
    autonumber
    actor Usuario
    participant UI as TFormMain<br/>UI VCL
    participant Task as TTask<br/>Thread de consulta
    participant Service as TConsultaCEPService
    participant Gateway as IGatewayEndereco<br/>TViaCEPAdapter
    participant API as API ViaCEP
    participant Repo as IRepositorioConsulta<br/>TRepositorioConsultaFireDAC
    participant DB as Firebird<br/>CONSULTA_CEP

    Usuario->>UI: Digita CEP e clica Buscar
    UI->>UI: Captura CEP do TEdit
    UI->>UI: Desabilita botao e mostra "Consultando..."
    UI->>Task: Inicia TTask.Run

    Task->>Service: ConsultarCEP(CEP)
    Service->>Service: Valida formato do CEP

    alt CEP invalido
        Service-->>Task: Levanta erro de validacao
        Task-->>UI: TThread.Queue com mensagem
        UI->>UI: Exibe "CEP invalido"
        UI->>UI: Reabilita controles
    else CEP valido
        Service->>Gateway: BuscarEndereco(CEP)
        Gateway->>API: HTTP GET /ws/{cep}/json/

        alt CEP encontrado
            API-->>Gateway: JSON com endereco
            Gateway-->>Service: TDadosEnderecoDTO rcSucesso
        else CEP nao encontrado
            API-->>Gateway: JSON com erro=true
            Gateway-->>Service: TDadosEnderecoDTO rcCEPNaoEncontrado
        else Falha de rede ou timeout
            Gateway-->>Service: Excecao HTTP
            Service->>Service: Converte excecao em DTO rcErroAPI
        end

        Service->>Service: Monta TConsultaCEPRecord
        Service->>Repo: Salvar(Consulta)
        Repo->>DB: EXECUTE PROCEDURE SP_SALVAR_CONSULTA
        DB-->>Repo: ID gerado
        Repo-->>Service: Retorna ID
        Service-->>Task: Retorna TDadosEnderecoDTO

        Task-->>UI: TThread.Queue com resultado
        UI->>UI: Exibe endereco ou mensagem
        UI->>Service: ObterHistorico()
        Service->>Repo: ListarTodos()
        Repo->>DB: SELECT historico
        DB-->>Repo: Registros
        Repo-->>Service: TArray<TConsultaCEPRecord>
        Service-->>UI: Historico
        UI->>UI: Atualiza grid
        UI->>UI: Reabilita controles
    end
```

### Leitura rapida do diagrama

| Etapa | Quem faz | Responsabilidade |
|---|---|---|
| 1 | `TFormMain` | Recebe o clique e inicia a consulta em thread |
| 2 | `TTask` | Executa a consulta fora da thread principal |
| 3 | `TConsultaCEPService` | Valida, coordena gateway e repositorio |
| 4 | `TViaCEPAdapter` | Chama a API externa e traduz JSON para DTO |
| 5 | `TRepositorioConsultaFireDAC` | Salva auditoria e lista historico |
| 6 | `Firebird` | Persiste os dados da consulta |
| 7 | `TThread.Queue` | Devolve a atualizacao para a UI com seguranca |

### Versao em Linhas

```text
USUARIO
  |
  | digita CEP e clica em Buscar
  v
+-----------------------------+
| UI - TFormMain              |
| - le o CEP do TEdit         |
| - desabilita controles      |
| - mostra "Consultando..."   |
+-----------------------------+
  |
  | inicia consulta em background
  v
+-----------------------------+
| THREAD - TTask.Run          |
| - nao trava a tela          |
+-----------------------------+
  |
  | chama ConsultarCEP(CEP)
  v
+-----------------------------+
| SERVICE                     |
| TConsultaCEPService         |
| - valida formato do CEP     |
| - coordena gateway e banco  |
+-----------------------------+
  |
  | se CEP invalido
  |------------------------------+
  |                              |
  v                              |
+-----------------------------+  |
| ERRO DE VALIDACAO           |  |
| - nao chama API             |  |
| - nao salva no banco        |  |
+-----------------------------+  |
  |                              |
  | TThread.Queue                |
  v                              |
+-----------------------------+  |
| UI                           |<+
| - exibe "CEP invalido"       |
| - reabilita controles        |
+-----------------------------+


FLUXO COM CEP VALIDO

+-----------------------------+
| SERVICE                     |
+-----------------------------+
  |
  | chama BuscarEndereco(CEP)
  v
+-----------------------------+
| GATEWAY                     |
| TViaCEPAdapter              |
| - monta URL                 |
| - faz HTTP GET              |
+-----------------------------+
  |
  | GET /ws/{cep}/json/
  v
+-----------------------------+
| API VIACEP                  |
| - retorna JSON              |
+-----------------------------+
  |
  | JSON
  v
+-----------------------------+
| GATEWAY                     |
| - converte JSON em DTO      |
+-----------------------------+
  |
  | TDadosEnderecoDTO
  v
+-----------------------------+
| SERVICE                     |
| - monta TConsultaCEPRecord  |
+-----------------------------+
  |
  | chama Salvar(Consulta)
  v
+-----------------------------+
| REPOSITORY                  |
| TRepositorioConsultaFireDAC |
| - prepara parametros        |
| - executa procedure         |
+-----------------------------+
  |
  | EXECUTE PROCEDURE
  v
+-----------------------------+
| FIREBIRD                    |
| CONSULTA_CEP                |
| - grava historico           |
| - gera ID                   |
+-----------------------------+
  |
  | ID gerado
  v
+-----------------------------+
| REPOSITORY                  |
| - retorna para o service    |
+-----------------------------+
  |
  v
+-----------------------------+
| SERVICE                     |
| - retorna DTO para a thread |
+-----------------------------+
  |
  | TThread.Queue
  v
+-----------------------------+
| UI - TFormMain              |
| - exibe resultado           |
| - chama ObterHistorico      |
| - atualiza grid             |
| - reabilita controles       |
+-----------------------------+
```

---

<div align="center">

**ConsultaCEP** demonstra como uma funcionalidade simples pode ser construida com arquitetura limpa, baixo acoplamento e foco em manutencao.

`Delphi` · `VCL` · `Firebird` · `FireDAC` · `DUnitX` · `Interfaces` · `Repository` · `Adapter`

</div>
