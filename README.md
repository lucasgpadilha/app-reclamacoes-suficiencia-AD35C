# Reclamações UTFPR

App de solicitações e reclamações para a UTFPR, desenvolvido em Flutter com Supabase como backend.

## Instalação e Configuração

### Pré-requisitos

- Flutter SDK 3.x instalado ([guia oficial](https://docs.flutter.dev/get-started/install))
- Android Studio com emulador configurado ou dispositivo Android conectado via USB
- Conexão com internet (o app usa Supabase na nuvem)

### Passos para rodar

1. Clone o repositório:
```bash
git clone <url-do-repositorio>
cd app-reclamacoes-suficiencia-AD35C
```

2. Instale as dependências:
```bash
flutter pub get
```

3. Conecte um dispositivo Android ou inicie um emulador:
```bash
flutter emulators --launch <nome_do_emulador>
```

4. Execute o projeto:
```bash
flutter run
```

O app deve abrir na tela de login.

## Dados para Teste

As credenciais de teste e chaves de API do Supabase foram enviadas por email ao professor.

Também é possível criar uma conta nova pela tela de cadastro (a confirmação de email está desabilitada).

### Estrutura do banco (Supabase)

Tabela `solicitations`:
| Coluna | Tipo |
|---|---|
| id | uuid (PK, gerado auto) |
| title | text |
| description | text |
| photo_url | text (nullable) |
| latitude | float8 |
| longitude | float8 |
| user_id | uuid (FK auth.users) |
| user_name | text |
| created_at | timestamptz |

Tabela `comments`:
| Coluna | Tipo |
|---|---|
| id | uuid (PK, gerado auto) |
| solicitation_id | uuid (FK solicitations) |
| user_id | uuid |
| user_name | text |
| text | text |
| created_at | timestamptz |

Storage bucket: `solicitation-photos` (público)

## Funcionalidades

- Login e cadastro de usuários (Supabase Auth)
- Listagem de todas as solicitações públicas
- Criar nova solicitação com título, descrição, foto da câmera e localização GPS automática
- Visualizar detalhes da solicitação com foto expandível (toque na foto para zoom)
- Adicionar comentários em qualquer solicitação
- Editar e excluir apenas as solicitações próprias (proteção de ownership)
- Logout para trocar de conta
- Pull-to-refresh na lista

## Tecnologias e Dependências

- **Flutter 3.x** — framework mobile
- **Supabase** — Auth, Database (PostgreSQL) e Storage
- **GoRouter** — navegação declarativa
- **Provider** — gerenciamento de estado
- **ImagePicker** — captura de foto pela câmera
- **Geolocator** — localização GPS do dispositivo

## Permissões Android

O app solicita as seguintes permissões (configuradas no AndroidManifest.xml):

- `CAMERA` — para tirar foto da solicitação
- `ACCESS_FINE_LOCATION` — para capturar a localização GPS
- `ACCESS_COARSE_LOCATION` — localização aproximada
- `INTERNET` — comunicação com o Supabase
