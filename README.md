<p align="center">
  <img src="assets/FLUI-logo.png" alt="FLUI ProgressBar 4D Logo" width="280">
</p>

<h1 align="center">FluiProgressBar4D</h1>

<p align="center">
  <strong>Componente moderno de barras de progresso, medidores radiais e monitoramento de uptime para Delphi VCL inspirado no Shadcnblocks Progress, com renderização GDI+ anti-aliased, 6 estilos visuais, animações 60fps e cores automáticas por limite.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Delphi-VCL-red.svg" alt="Delphi VCL">
  <img src="https://img.shields.io/badge/Render-GDI%2B%20Anti--Aliasing-blue.svg" alt="GDI+">
  <img src="https://img.shields.io/badge/Palette-FLUI-2563EB.svg" alt="Palette FLUI">
  <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License">
  <img src="https://img.shields.io/badge/Platform-Windows-lightgrey.svg" alt="Windows">
</p>

---

## 📸 Demonstração

<p align="center">
  <img src="assets/demo-preview.png" alt="Demonstração Interativa FluiProgressBar4D" width="850">
</p>

---

## 🌟 Destaques e Recursos

- 🎨 **6 Estilos Visuais (`TFluiProgressStyle`):**
  - `psLinear`: Barra horizontal moderna com bordas arredondadas (`Rounding` pílula ou customizado), gradiente linear (`UseGradient`), listras diagonais animadas (`Striped` + `AnimatedStripes`), efeito brilho deslizante (`ShowShimmer`) e 5 posições de rótulo (`plpTop`, `plpRight`, `plpInside`, `plpBottom`, `plpNone`).
  - `psCircular`: Anel radial 360° anti-aliased com pontas arredondadas (`StrokeWidth`), gradiente opcional, percentual e subtítulo centralizados.
  - `psSemiCircle`: Medidor semicircular de 180° ideal para painéis de carga e métricas rápidas com valor e legenda centralizados.
  - `psArcGauge`: Medidor de performance de 270° com faixas sutis de limite (Verde/Âmbar/Vermelho), marcações radiais (`ShowTicks`) e ponteiro opcional (`ShowNeedle`).
  - `psSteps`: Barra segmentada por etapas (`StepCount`, `StepGap`) para fluxos de onboarding e processos multifase, diferenciando segmentos concluídos, ativos (com preenchimento parcial animado) e pendentes.
  - `psUptimeBar`: Faixa cronológica de disponibilidade diária (`UptimeBarCount` padrão 30, `UptimeData` com `'O'` Operacional, `'D'` Degradado, `'X'` Indisponível, `'N'` Sem dados), com destaque interativo ao passar o mouse, tooltip dinâmico por dia e cálculo agregado de uptime.
- 🎬 **Motor de Animação 60fps (`AnimateValue`, `Indeterminate`):** Transições suavizadas com *ease-out* cúbico ao alterar `Position`, modo indeterminado fluido tanto em barras lineares quanto em anéis/medidores e desligamento automático do timer quando ocioso (100% seguro em design-time).
- 🚦 **Cores Automáticas por Limite (`AutoThresholdColors`):** Alterna automaticamente entre `ColorSuccess` (Emerald), `ColorWarning` (Amber) e `ColorDanger` (Rose) conforme `ThresholdWarning` e `ThresholdDanger`, com suporte a `InvertThresholds` para métricas onde valores altos são positivos (ex.: bateria ou pontuação de saúde).
- ⚡ **Eventos Ricos:** `OnChange`, `OnComplete` (disparado ao atingir `Max`) e `OnSegmentHover(Sender, Index, StatusLabel)` para inspeção interativa de dias de uptime e etapas.
- 🧩 **Pure VCL + GDI+:** Zero dependências externas, renderização em buffer offscreen livre de flicker e gerenciamento determinístico de recursos GDI/GDI+.

---

## 📦 Instalação

1. Abra o Delphi IDE (compatível do Delphi XE ao Delphi 12 Athens).
2. Abra o pacote `FluiProgressBar4D.dpk` localizado na raiz do projeto.
3. No painel **Project Manager**, clique com o botão direito em `FluiProgressBar4D.bpl`:
   - Selecione **Build** (ou `Shift + F9`).
   - Selecione **Install**.
4. O componente **`TFluiProgressBar`** será registrado na paleta de componentes sob a categoria **FLUI**.
5. Adicione a pasta `src` ao **Library Path** do Delphi:
   - Acesse **Tools > Options > Language > Delphi > Library**.
   - Em **Selected Platform** (Win32 / Win64), adicione `...\FluiProgressBar4D\src` ao campo **Library Path**.

---

## 📋 Propriedades do Componente

### 📊 Valor, Faixa e Animação

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `Min` | `Double` | `0` | Valor mínimo da escala de progresso. |
| `Max` | `Double` | `100` | Valor máximo da escala de progresso. |
| `Position` | `Double` | `65` | Valor atual dentro do intervalo `[Min, Max]`. |
| `Percent` | `Double` (somente leitura) | `65` | Percentual normalizado calculado entre `0` e `100`. |
| `AnimateValue` | `Boolean` | `True` | Suaviza alterações de `Position` com animação ease-out cúbica em runtime. |
| `AnimationDuration` | `Integer` | `320` | Duração da animação de valor em milissegundos (`40` a `2500`). |
| `Indeterminate` | `Boolean` | `False` | Ativa animação contínua indeterminada (barra deslizante ou arco orbital). |

---

### 🎨 Estilo, Geometria e Efeitos

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `Style` | `TFluiProgressStyle` | `psLinear` | Estilo visual (`psLinear`, `psCircular`, `psSemiCircle`, `psArcGauge`, `psSteps`, `psUptimeBar`). |
| `BarHeight` | `Integer` | `10` | Altura da barra em pixels nos estilos `psLinear` e `psSteps`. |
| `StrokeWidth` | `Integer` | `12` | Espessura do traço em pixels nos estilos `psCircular`, `psSemiCircle` e `psArcGauge`. |
| `Rounding` | `Integer` | `12` | Raio de arredondamento dos cantos (`0` = reto; valores `>= BarHeight / 2` formam pílula). |
| `StepCount` | `Integer` | `5` | Quantidade de segmentos no estilo `psSteps` (`2` a `24`). |
| `StepGap` | `Integer` | `6` | Espaçamento em pixels entre segmentos no estilo `psSteps`. |
| `TrackColor` | `TColor` | `$00E7E4E4` | Cor do trilho de fundo (Zinc-200 `#E4E4E7`). |
| `FillColor` | `TColor` | `$00EB6325` | Cor principal de preenchimento (Blue-600 `#2563EB`). |
| `FillColorEnd` | `TColor` | `$00ED3A7C` | Cor final quando `UseGradient = True` (Violet-600 `#7C3AED`). |
| `UseGradient` | `Boolean` | `False` | Aplica gradiente linear entre `FillColor` e `FillColorEnd`. |
| `Striped` | `Boolean` | `False` | Desenha listras diagonais translúcidas sobre a barra preenchida. |
| `AnimatedStripes` | `Boolean` | `False` | Anima continuamente as listras diagonais quando `Striped = True`. |
| `ShowShimmer` | `Boolean` | `False` | Exibe varredura de brilho suave (*shimmer*) sobre o preenchimento. |
| `ShowNeedle` | `Boolean` | `False` | Exibe ponteiro indicador central no estilo `psArcGauge`. |
| `ShowTicks` | `Boolean` | `True` | Exibe marcações radiais sutis no interior do arco em `psArcGauge`. |

---

### 🚦 Cores Automáticas por Limite (Thresholds)

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `AutoThresholdColors` | `Boolean` | `False` | Seleciona automaticamente a cor ativa conforme o percentual atual. |
| `ThresholdWarning` | `Double` | `60` | Percentual a partir do qual entra na faixa de atenção (`ColorWarning`). |
| `ThresholdDanger` | `Double` | `85` | Percentual a partir do qual entra na faixa crítica (`ColorDanger`). |
| `ColorSuccess` | `TColor` | `$00699605` | Cor de estado saudável/operacional (Emerald `#059669`). |
| `ColorWarning` | `TColor` | `$000677D9` | Cor de alerta/degradado (Amber `#D97706`). |
| `ColorDanger` | `TColor` | `$00481DE1` | Cor crítica/indisponível (Rose `#E11D48`). |
| `InvertThresholds` | `Boolean` | `False` | Inverte a escala para que percentuais altos sejam verdes e baixos vermelhos. |

---

### 🏷️ Rótulos, Tipografia e Uptime

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `''` | Título principal exibido no cabeçalho ou rodapé do componente. |
| `StatusText` | `string` | `''` | Texto auxiliar de status ou subtítulo central nos medidores. |
| `ShowPercentage` | `Boolean` | `True` | Exibe o percentual formatado (ou percentual de uptime em `psUptimeBar`). |
| `LabelPosition` | `TFluiProgressLabelPosition` | `plpTop` | Posição do rótulo no modo linear (`plpTop`, `plpRight`, `plpInside`, `plpBottom`, `plpNone`). |
| `PercentageDecimals` | `Integer` | `0` | Casas decimais exibidas no percentual (`0`, `1` ou `2`). |
| `SubtitleFont` | `TFont` | `Google Sans, 8, Zinc-500` | Fonte utilizada no `StatusText` e nas legendas secundárias. |
| `ValueFont` | `TFont` | `Google Sans, 16, Bold` | Fonte utilizada no valor central dos estilos radiais e medidores. |
| `UptimeBarCount` | `Integer` | `30` | Quantidade de dias exibidos no estilo `psUptimeBar` (`5` a `90`). |
| `UptimeData` | `string` | `''` | Sequência de status diários (`'O'` Operacional, `'D'` Degradado, `'X'` Indisponível, `'N'` Sem dados). |
| `UptimeNoDataColor` | `TColor` | `$00E7E4E4` | Cor das barras marcadas com `'N'` (sem dados). |

---

### ⚡ Eventos e Métodos Públicos

| Membro | Assinatura | Descrição |
| :--- | :--- | :--- |
| `OnChange` | `TNotifyEvent` | Disparado sempre que `Position` é alterado. |
| `OnComplete` | `TNotifyEvent` | Disparado quando `Position` atinge `Max`. |
| `OnSegmentHover` | `procedure(Sender: TObject; Index: Integer; const StatusLabel: string)` | Disparado ao mover o mouse sobre barras de `psUptimeBar` ou etapas de `psSteps` (`Index = -1` ao sair). |
| `StepBy` | `procedure StepBy(ADelta: Double);` | Incrementa ou decrementa `Position` com animação suave. |
| `Reset` | `procedure Reset;` | Retorna `Position` ao valor `Min`. |
| `SetUptimeDay` | `procedure SetUptimeDay(AIndex: Integer; AStatus: Char);` | Define o status de um dia específico (`0..UptimeBarCount-1`). |
| `GenerateSampleUptime` | `procedure GenerateSampleUptime(ADays: Integer = 30);` | Gera uma série realista de telemetria para testes e dashboards. |
| `GetUptimePercentage` | `function GetUptimePercentage: Double;` | Calcula a disponibilidade agregada (`'O'=100%`, `'D'=50%`, `'X'=0%`, ignorando `'N'`). |

---

## 🧩 Tipos e Enumeradores

```pascal
type
  TFluiProgressStyle = (
    psLinear,      // Barra linear com gradiente, shimmer e listras
    psCircular,    // Anel circular 360 graus com pontas arredondadas
    psSemiCircle,  // Medidor semicircular de 180 graus
    psArcGauge,    // Medidor de performance 270 graus com faixas, ticks e ponteiro
    psSteps,       // Barra segmentada por etapas para onboarding/workflows
    psUptimeBar    // Faixa cronológica interativa de uptime diário
  );

  TFluiProgressLabelPosition = (
    plpTop,        // Título à esquerda e percentual à direita acima da barra
    plpRight,      // Percentual alinhado à direita da barra
    plpInside,     // Percentual centralizado no interior da barra
    plpBottom,     // Rótulo e percentual abaixo da barra
    plpNone        // Exibe apenas a barra limpa
  );

  TFluiProgressSegmentHoverEvent = procedure(Sender: TObject; Index: Integer;
    const StatusLabel: string) of object;
```

---

## 💻 Exemplo de Uso via Código

```pascal
uses
  FluiProgressBar4D, Vcl.Graphics;

procedure TFormDashboard.ConfigurarIndicadores;
var
  BarUpload: TFluiProgressBar;
  GaugeCpu: TFluiProgressBar;
  UptimeApi: TFluiProgressBar;
begin
  // 1. Barra Linear com Gradiente e Shimmer
  BarUpload := TFluiProgressBar.Create(Self);
  BarUpload.Parent := Self;
  BarUpload.SetBounds(24, 24, 420, 56);
  BarUpload.Style := psLinear;
  BarUpload.UseGradient := True;
  BarUpload.ShowShimmer := True;
  BarUpload.FillColor := FLUI_BLUE_600;
  BarUpload.FillColorEnd := FLUI_VIOLET;
  BarUpload.Title := 'Enviando backup_sistema.zip';
  BarUpload.StatusText := '72 MB de 100 MB transferidos';
  BarUpload.Position := 72;

  // 2. Medidor 270° com Limites Automáticos e Ponteiro
  GaugeCpu := TFluiProgressBar.Create(Self);
  GaugeCpu.Parent := Self;
  GaugeCpu.SetBounds(24, 96, 160, 128);
  GaugeCpu.Style := psArcGauge;
  GaugeCpu.AutoThresholdColors := True;
  GaugeCpu.ShowNeedle := True;
  GaugeCpu.Title := 'Uso de CPU';
  GaugeCpu.StatusText := 'Pico';
  GaugeCpu.Position := 88;

  // 3. Faixa de Uptime de 30 Dias Interativa
  UptimeApi := TFluiProgressBar.Create(Self);
  UptimeApi.Parent := Self;
  UptimeApi.SetBounds(200, 120, 360, 68);
  UptimeApi.Style := psUptimeBar;
  UptimeApi.Title := 'API Gateway • Produção';
  UptimeApi.GenerateSampleUptime(30);
  UptimeApi.SetUptimeDay(29, 'O'); // Hoje operacional
end;
```

---

## 🖥️ Projeto Demo

O repositório acompanha um aplicativo demonstrativo interativo na pasta [`demo/`](demo/) seguindo o padrão visual oficial **FLUI**:

- **Painel de Controle (`Configurações | Props`):** Controles ao vivo para alternar entre os 6 estilos, mover `Position`, iniciar a animação **Simular Upload**, ajustar espessura/arredondamento/etapas, ligar efeitos (`Indeterminate`, `AnimateValue`, `Striped`, `AnimatedStripes`, `ShowShimmer`, `UseGradient`, `AutoThresholdColors`, `ShowNeedle`), personalizar rótulos e cores, e gerar séries de Uptime.
- **Vitrine de Componentes:** Card de pré-visualização ao vivo com log de eventos (`OnChange`, `OnComplete`, `OnSegmentHover`), card de variantes lineares (Upload com Shimmer, Listras Animadas, Stepper de Onboarding e Loader Indeterminado) e card de métricas de dashboard (Anel Circular, Semicírculo, Medidor 270° com ponteiro e Barra de Uptime de 30 dias com inspeção por hover).
- **Identidade Visual FLUI:** Logo oficial (`assets/FLUI-logo.png`) embutida como recurso `RCDATA` (`FLUI_LOGO`) e tipografia **Google Sans** carregada em runtime via `AddFontResourceEx`.

### Compilação via Linha de Comando (Delphi 10.3 Rio)

```bat
call "C:\Program Files (x86)\Embarcadero\Studio\20.0\bin\rsvars.bat"
brcc32 FluiProgressBar4D.rc
dcc32 -B -Q -N0build -LEbuild -LNbuild FluiProgressBar4D.dpk
brcc32 demo\DemoProgressBar.rc
dcc32 -B -Q -Usrc -Edemo\Win32\Debug -N0demo\Win32\Debug demo\DemoProgressBar.dpr
```

---

## 🛠️ Tecnologias e Requisitos

- **Embarcadero Delphi:** Compatível do Delphi XE ao Delphi 12 Athens (validado em Delphi 10.3 Rio `dcc32` com 0 erros, 0 warnings e 0 hints).
- **Framework:** VCL (Visual Component Library).
- **Bibliotecas Requeridas:** `rtl`, `vcl`, `vclimg`, `Winapi.GDIPAPI`, `Winapi.GDIPOBJ` (GDI+ nativo do Windows, zero dependências externas).

---

## 📄 Licença

Este projeto é disponibilizado sob a licença **MIT**. Sinta-se livre para usar, estudar, modificar e distribuir em projetos pessoais e comerciais.
