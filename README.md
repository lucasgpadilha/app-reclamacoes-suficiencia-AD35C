# Reclamações UTFPR

App de solicitações e reclamações para a UTFPR, desenvolvido em Flutter com Supabase.

## Funcionalidades

- Login e cadastro de usuários
- Listar solicitações públicas
- Criar nova solicitação com foto (câmera) e localização GPS
- Visualizar detalhes da solicitação
- Adicionar comentários nas solicitações
- Editar e excluir solicitações próprias

## Como rodar

1. Instalar dependências:
```
flutter pub get
```

2. Rodar no emulador ou dispositivo:
```
flutter run
```

## Configuração Supabase

O projeto usa Supabase como backend. As tabelas necessárias são:

- `solicitations` — id, title, description, photo_url, latitude, longitude, user_id, user_name, created_at
- `comments` — id, solicitation_id, user_id, user_name, text, created_at

Storage bucket: `solicitation-photos`

## Tecnologias

- Flutter 3.x
- Supabase (Auth + Database + Storage)
- GoRouter (navegação)
- Provider (gerenciamento de estado)
- ImagePicker (câmera)
- Geolocator (GPS)

## Conta de teste

- Email: teste@teste.com
- Senha: 123456
