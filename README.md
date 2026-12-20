<h1 align="center">🛰️ SpaceDesk Android AutoDock</h1>

<p align="center">
  Script para tablets Android antigos que transforma o tablet em um relógio de mesa que vira segundo monitor automaticamente.
  Quando o PC liga, o tablet abre o app configurado (Fully Kiosk ou SpaceDesk) e o traz para a frente. Quando o PC desliga, volta para o app de relógio.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Status-Funcionando-brightgreen">
  <img src="https://img.shields.io/badge/Plataforma-Android-3DDC84?logo=android">
  <img src="https://img.shields.io/badge/Execução-Termux-red?logo=gnubash">
  <img src="https://img.shields.io/badge/Fonte-SpaceDesk-orange">
  <img src="https://img.shields.io/badge/Idioma-PT--BR-purple">
  <img src="https://img.shields.io/badge/Root-Não%20necessário-blue">
</p>

---

## ✨ Funcionalidades

- **Detecção do PC pela rede:** testa por ping e, se falhar, tenta a porta 135 do Windows. Tenta o nome do PC e depois um IP de reserva. Não usa a porta do SpaceDesk, então não dispara a janela "Connection Notification" no Windows. Tolera falhas isoladas antes de considerar o PC desligado.
- **Controle dos apps:** abre o app escolhido (Fully Kiosk ou SpaceDesk) com o PC ligado e volta ao relógio com o PC desligado. Usa o nome do pacote, traz o app para a frente se já estiver aberto e não precisa de root.
- **Configuração simples:** todas as opções ficam nas primeiras linhas do script. Funciona com qualquer app de relógio.
- **Inicialização automática:** sobe com o tablet via Termux:Boot, mantém o tablet acordado (wake lock) e roda em segundo plano.

---

## 🧩 Como funciona

| Script | Onde fica | Papel |
|---|---|---|
| `monitor.sh` | Pasta **Download** do tablet | **Instalador.** Roda uma vez para gerar (ou atualizar) o monitor |
| `monitor_pc.sh` | Home do Termux (`~/monitor_pc.sh`) | **Monitor.** Fica em loop verificando o PC e trocando de app |

O `monitor.sh` contém um comando que grava o `~/monitor_pc.sh`, por isso é preciso **executá-lo**. Só copiar o arquivo para o tablet não instala nada.

---

## 🚀 Como utilizar

### 1. Instalar o Termux

A versão da Play Store está desatualizada. Instale pelo **F-Droid**:

1. Baixe e instale o APK de [Termux](https://f-droid.org/packages/com.termux/) e de [Termux:Boot](https://f-droid.org/packages/com.termux.boot/).
2. Abra o **Termux:Boot** uma vez, senão ele não se registra para iniciar com o sistema.

> Instale os dois da **mesma fonte** (F-Droid). Misturar com Play Store ou GitHub causa conflito de assinatura.

### 2. Preparar o PC

1. **Fixe o IP** do PC com uma reserva de DHCP no roteador e descubra o IP com `ipconfig`.
2. **Libere o ping** (PowerShell como administrador):

```
netsh advfirewall firewall add rule name="Permitir ping" protocol=icmpv4:8,any dir=in action=allow
```

> Se a rede do PC estiver como **Pública**, o Windows bloqueia o ping mesmo com a regra. Mude para **Privada** nas configurações de rede ou use: `Set-NetConnectionProfile -InterfaceAlias "Ethernet" -NetworkCategory Private`

3. Instale o driver do [SpaceDesk](https://SpaceDesk.net/) no PC e o app no tablet.

### 3. Instalar o monitor no Termux

Envie o `monitor.sh` para a pasta **Download** do tablet e, no Termux:

```bash
termux-setup-storage
bash ~/storage/downloads/monitor.sh
ls -l ~/monitor_pc.sh   # confere se foi criado
```

Toque em **Permitir** quando o Android pedir acesso ao armazenamento.

> Não use `cp` do `monitor.sh` por cima do `~/monitor_pc.sh`: ele é um instalador e não funcionaria como monitor.

> Erro `bad interpreter` ou instalador que não termina? Provavelmente há fins de linha do Windows: `sed 's/\r$//' ~/storage/downloads/monitor.sh | bash`

### 4. Configurar

Opções no início do `monitor.sh`:

| Variável | Descrição |
|---|---|
| `PC_NOME` | Nome do PC na rede (ex.: `Phobos`). O Android costuma não resolver nomes do Windows, por isso existe o IP de reserva |
| `PC_IP_RESERVA` | IP fixo do PC (ex.: `192.168.100.71`). Pode ficar vazio |
| `PORTA_TESTE` | Porta do Windows usada quando o ping falha (padrão `135`). Não é a do SpaceDesk |
| `SpaceDesk` | Pacote do SpaceDesk (`ph.SpaceDesk.beta`) |
| `FULLY` | Pacote do Fully Kiosk (`de.ozerov.fully`) |
| `RELOGIO` | Pacote do app de relógio (`com.cama.app.huge80sclockPro`) |
| `APP_PC` | App que abre com o PC ligado: `"$SpaceDesk"` ou `"$FULLY"` |
| `INTERVALO` | Segundos entre verificações (padrão `5`) |
| `FALHAS_PARA_DESLIGAR` | Falhas seguidas para considerar o PC desligado (padrão `3`) |

Depois de editar o `monitor.sh`, rode o instalador de novo. Edições feitas direto no `~/monitor_pc.sh` (`nano`) são perdidas na próxima execução do instalador.

Teste se o tablet enxerga o PC: `ping -c 1 192.168.100.71`

### 5. Conferir os apps

Teste cada app à mão (ele deve abrir na frente):

```bash
LD_LIBRARY_PATH= /system/bin/am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -f 0x00020000 -p de.ozerov.fully
```

Troque o pacote para testar os outros. Para achar o pacote de outro relógio:

```bash
LD_LIBRARY_PATH= /system/bin/pm list packages | grep -i clock
```

### 6. Testar o script

```bash
~/monitor_pc.sh
```

- **Ligue o PC:** em poucos segundos o app de `APP_PC` abre na frente.
- **Desligue o PC:** em cerca de 15 segundos (3 falhas de 5 s) o relógio volta.

Pare com `Ctrl+C`. O monitor não escreve nada no terminal; para registrar as trocas, adicione no início da função `abrir_app()` do `monitor.sh` (e rode o instalador de novo):

```bash
echo "$(date) abrindo $1" >> ~/monitor.log
```

### 7. Rodar em segundo plano

```bash
nohup ~/monitor_pc.sh > ~/monitor_pc.log 2>&1 &
pgrep -af monitor_pc.sh   # uma linha = rodando
```

### 8. Permissões do Android

Em **Configurações, Apps, Termux** (e também no **Termux:Boot**): ative **Exibir sobre outros apps** e deixe a **Bateria sem restrições**.

### 9. Iniciar junto com o tablet

```bash
mkdir -p ~/.termux/boot
cp boot/start.sh ~/.termux/boot/start.sh
chmod +x ~/.termux/boot/start.sh
```

O `boot/start.sh` precisa iniciar o `~/monitor_pc.sh`. Reinicie o tablet, espere 1 a 2 minutos e confira com `pgrep -fa monitor_pc.sh`.

---

## 🔁 Atualizar o monitor

Depois de mudar qualquer opção, regrave e reinicie (o loop antigo mantém os valores antigos até ser encerrado):

```bash
bash ~/storage/downloads/monitor.sh
pkill -f monitor_pc.sh
nohup ~/monitor_pc.sh > ~/monitor_pc.log 2>&1 &
```

---

## 🛠️ Tecnologias

<ul>
<li>Shell Script (Bash)</li>
<li>Termux e Termux:Boot</li>
<li>Activity Manager do Android (<code>am</code>)</li>
<li>SpaceDesk e Fully Kiosk Browser</li>
<li>ICMP (ping) e teste de porta TCP</li>
</ul>

---

## 🩺 Solução de problemas

**Abre o app errado (ex.: SpaceDesk em vez do Fully).** Geralmente é uma versão antiga do monitor rodando ou o instalador não foi executado:

```bash
grep 'APP_PC=' ~/monitor_pc.sh
pkill -f monitor_pc.sh
nohup ~/monitor_pc.sh > ~/monitor_pc.log 2>&1 &
```

O `grep` deve mostrar `APP_PC="$FULLY"` (ou `"$SpaceDesk"`). Se não mostrar nada, rode `bash ~/storage/downloads/monitor.sh` e reinicie.

**Continua abrindo o app errado.** Veja se o SpaceDesk ou o Fully têm início automático/reconexão ao detectar o servidor, e se há outro script em `~/.termux/boot/` chamando uma cópia antiga do monitor.

**O monitor não detecta o PC.** Teste `ping -c 1 IP_DO_PC` no Termux. Se falhar, confira a regra de ping e se a rede do PC está como **Privada**.

---

## ⚠️ Observações

- Testado em um tablet Android antigo, sem root. Outras versões podem exigir ajustes.
- O PC precisa de IP fixo e responder a ping ou ter a porta de teste acessível.
- O monitor detecta o PC ligado, mas não garante que o servidor do SpaceDesk já esteja pronto; se o app abrir antes da hora, ele tenta reconectar.
- Se o PC apenas suspender e parar de responder, o tablet volta para o relógio.
- Os nomes de pacote podem mudar com atualizações dos apps.

---

## 🗑️ Parar e remover

```bash
pkill -f monitor_pc.sh
rm ~/.termux/boot/start.sh
rm ~/monitor_pc.sh
termux-wake-unlock
```

---

<p align="center">
  Desenvolvido para dar uma segunda vida a tablets antigos. 🛰️
</p>
