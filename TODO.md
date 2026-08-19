# TODO — Life Calendar

Pendências e próximos passos. Riscar com `- [x]` ao concluir.

## Assinatura e publicação

- [ ] **Gerar keystore de assinatura** (hoje o workflow usa a debug key):
  1. `keytool -genkeypair -v -keystore keystore.jks -alias life_calendar \
     -keyalg RSA -keysize 4096 -validity 10000 -storetype JKS`
  2. `base64 -w0 keystore.jks`
  3. Guardar o `.jks` em local seguro (perda da chave = não atualiza o app na
     Play Store).
  4. Adicionar secrets no GitHub (Settings → Secrets and variables → Actions):
     `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`.
  5. **NUNCA commitar o `.jks` no repo**.
- [ ] Criar tag `v1.0.0` e publicar release (`git tag v1.0.0 && git push origin v1.0.0`)
      e conferir que o workflow builda, assina e verifica o APK.

## App

- [ ] Confirmar comportamento do ícone do app em aparelhos com tema escuro
      (fundo branco fixo via adaptive icon).
- [ ] Revisar traduções pt-BR/es/en depois do app em uso (números, frases de
      onboard).
- [ ] Escolher ícone com pontos âmbar ou manter branco (decisão do usuário).

## Publicação nas lojas

- [ ] Decidir: F-Droid (builde do source, chave própria) e/ou Play Store
      (Play App Signing + upload key).
- [ ] Preparar listagem (screenshots, descrição, política de privacidade se
      precisar).