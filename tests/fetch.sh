#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
work=$(mktemp -d .reference.XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
gui=gui/35af53c3b97d54ff756e1cf6516b92172131112a/web
smithers=smithers/ca6cf196374c4f0c77f6b3fdceff5bbbce9f6844

# The two archive snapshots have many byte-identical modules. A single hash
# denotes an identical pair. Check both upstream revisions independently.
fetch() {
  local file=$1 name tree digest
  for name in gui smithers; do
    mkdir -p "$work/$name/$(dirname "$file")"
    if [[ $name == gui ]]; then
      tree=$gui
      digest=$2
    else
      tree=$smithers
      digest=${3:-$2}
    fi
    curl -fsSL --retry 3 --max-time 60 \
      "https://raw.githubusercontent.com/smithersai/$tree/packages/smithers/ui/$file" \
      -o "$work/$name/$file"
    echo "$digest  $work/$name/$file" | sha256sum -c -
  done
}

fetch src/styles.tsx 60d60d52ffda9c2b586ca84184ac91335aaad69cad044028af6349736c66bde3
fetch ui-css/src/action-menu/actionMenuCss.ts 14a8497cea391171d2415f9056a273ad5b0cbfe2579b64ac35391929b8bd723d
fetch ui-css/src/adapters/xtermCss.ts 7ee035be32962d9cde949196acd13cdcbefb3f4fa40b7b4275d915c7414f39ed
fetch ui-css/src/agent-status/agentStatusCss.ts 0869ed0851e18d1e94166571b1fd56d74d5bf1ad029a8757022ab9ee95975508
fetch ui-css/src/agentic/plansTasksQueuesCss.ts 0e8589ebef2bfd5a5e97d954190ff30c8ab8f9b9764cee2abab5a91c2c26769e
fetch ui-css/src/agentic/reasoningToolsCss.ts c9bb51f418cddf5acf2a420430b5c4383f1cd2e8f900c932bf7cf493241a10b6 96dbb771d42796945fd114d0693a650132d031d0db5ea2af77196b55ded90a8f
fetch ui-css/src/agentic/sourcesCitationsCss.ts 11eccf0bc4b50d417435d5d1e54e215f027f95b31b558da86bc73d764f7595ea
fetch ui-css/src/agents/agentsCss.ts 77110255a6e33f5c0f4bdc497737b787cf0fc82638c2c545de0458408b934d67
fetch ui-css/src/approvals/approvalsCss.ts 7253e2d98ff85203288b2ef1df9d91dddbabe09f971f13ebf4064540586526da
fetch ui-css/src/artifacts/artifactsCss.ts 2e913286eeb7b59d85b3ad8f88d9a68e8d896d857fd9777da213cd42df61d4a7 b067ef3e6edb278cb753b1dfa62eaa6a3b1eb2d80e4f39fba09b6b7b8e3d2c9d
fetch ui-css/src/calendar/calendarCss.ts de4aa91e7d9be913f523e95235b06839c41774d1e2e413cc9f88896aeeb51fb2
fetch ui-css/src/canvas/canvasCss.ts d92f3983f29622c6d25631b368da67f41049f4840a88adfd3eba397923318dad
fetch ui-css/src/chat/chatTimelineCss.ts 50daf906c507ae2eeafa70859f3ebad4cf198bd04709fa3be3140e11ec4b95e5 3a3743fa06ee81f1a64aa4a0911552184602ba610b662547fa3b6894d90edadd
fetch ui-css/src/chat/conversationFoundationCss.ts 62f99c8a62fc17e49662f6c8ad236982785b2a3cc5c5cdcbffecfea9fdb63988
fetch ui-css/src/cn.ts 036b1f4d80b7cf1a847f87157ba2a25da8a50f6023bb0fc2148e097cb99b0656
fetch ui-css/src/collaboratorsCss.ts 65a409e80701b830753302b8d7827d3332c3c86f258c3ad13f6c33b112813953
fetch ui-css/src/commandCss.ts eba536b1d0ac2ded4b9432ae113f3f56a986f3df4b9b88acf050cc4a8c35e694 8dae0b6dedc085027f2d468053d9f27ec279de61ca9a5c32f61764f08380e2bc
fetch ui-css/src/data-attributes.ts 6f4c969eca48e8d7c53c24c30c2baaba1602d77256c85fc14d009ea325c61b4e
fetch ui-css/src/docs-page/docsPageCss.ts 3351ec9a71a16b91692c0b77626c378390f524eb9d0cc810dd5df9d801e0f327
fetch ui-css/src/flow-draft-view/flowDraftViewCss.ts 4fec66235f0db8dcd819d6f88dc91e1ae31c842115dba1f38a6a223012bf0e49
fetch ui-css/src/flow-form-view/flowFormViewCss.ts 734fb4de91fa634bb339fbb4f3fcc5fbd6145520005336bba7bbc529642ff117 de9e4ab97c2f5545b31b1c470eb7ab200d3e7fca309072302b45ad6bc3a8bfb3
fetch ui-css/src/flow-graph/flowGraphCss.ts 45ebf87cab1ea4889d31d833143e8416a10dff1ff1fbe9a252097c06c6126c8f
fetch ui-css/src/focusRing.ts 09d348b5cba94994b34f0817ccee30a105e8e674228c19d45bdf93ab213aaea2
fetch ui-css/src/generated-view/generatedViewCss.ts 80e682ada72706092035f63277dd1ead506d3d38288966ffc4fcda99f2986b90
fetch ui-css/src/index.ts 94106f0c1cf7f873f24b571018168ecbbc0ea480263a74ede6527d82f84482a4
fetch ui-css/src/issues-view/issuesViewCss.ts 6800530fa8b62d2552c9017c829a94fb12f5a69147199824d096a6e9f9c643b4
fetch ui-css/src/item-conversation/itemConversationCss.ts f87c5675305070a7cb1deafca8f5594057742d022fe79e3939c4659a76ef77d7
fetch ui-css/src/json-value/jsonValueCss.ts b12c298994cc08c36c0e07184f66516ce712e12149b3de06d56baeaed3ff2646
fetch ui-css/src/loading-delay.ts 7aa8c8ab735475d41bbb5a0274d449a49a0829c9f826237f5eb0cc89df18e00f
fetch ui-css/src/profileCss.ts 5be8bfe7bfb405e9e249dcaf9dd36ddfacf8998b00a59facac36d0f908c3da55 c2041dcb2c02531f342eeabfbcf4ac7cad7944ab80fe06aad72f4052e0b80e36
fetch ui-css/src/prompt/promptAttachmentsCss.ts bbdcf6b1c15b9ba07cbdd5c9644a01a4c74ff6e95b5968caf450a829377b7191
fetch ui-css/src/repository-home/repositoryHomeCss.ts 7bf17291bc03eae7976348e66cfd3f53b74cba68c1e89f9001b80766450b680d b926b415f84790ff459d66e98378985859ab84db08db40240dc9d92551879dba
fetch ui-css/src/repositoryCss.ts cc6a0cf2e6ec92cd95fccbd007eeb06b4482e7cb8fcaf3e46abc378845e5b051 cc24901a43faeeea26f12508d0e08b55a4e5ca1b4de8a9ece7011a7955d059ff
fetch ui-css/src/run-page/runPageCss.ts 574bc4cd784eab0bf6cebaecba92e3a6406aa734d485bda38932208c8dd6491a
fetch ui-css/src/sandbox/sandboxCss.ts 1564b300756acb84eb8bd498f5bbc31c7faad21e3103165b9b558a3ccffcbde8 9bf4fa4ffb16318e0b0959f0ab5129369e4f14970dadb6447e0cf8b8fecd7cd7
fetch ui-css/src/sharingCss.ts 098fcfdc56f54c8d4a47159da253c8f392a5f2a294184f8ea97f9f437f9368c9 4657d0710f734bc8e25198ec1318427358e25bc778f72b2770ace7fa48343923
fetch ui-css/src/stack/todoDraftCardCss.ts 4306d7ea9a7d7614bf24344c36f1ce8f4e07a1b2ce2cb42fdabbe6ac6cebd06b
fetch ui-css/src/status.ts ea5ead1a7bb62cfde02c0263c525b284179ec6ea3dc57ec87bcbd739e47d2d07
fetch ui-css/src/style-constants.ts cd0c3ee45f91c061908c00bc4fb2dd12b05eeeac13facb2918383fb57642a1fa
fetch ui-css/src/tokens.ts e5910cb157c6b5e8a3526d24b2116c43deaaf2a83819759365eea5c85c6644b6 4687beb12ca1325dadc9645ac4d7e4db689f2c73e3e5b5601e9b9366c9b16793
fetch ui-css/src/triage-control/triageControlCss.ts 9f8331e01a15e3c224a512ff65bb404f3d039021111b10d7776873785c0d193c
fetch ui-css/src/uiCss.ts 3b15016c83e273d7ad7f3fa67695cc0de91ed3205ae3b41312cd3bcd3ef2e81f 0d1f3b18423daad35b3f49e2b9c21cfa3012d9bb90da9413d9aa1a5e3e3b2fcf
fetch ui-css/src/vault/vaultCss.ts 48afe47e94517296e7653897bde17e319b0de911c655d5d4baee474f48bf42b1 d81e7108f935873f6940f46b1cba2c9a954ee5ef64d2a11285ced8810f42d872
fetch ui-css/src/web-page/webPageCss.ts 8fba8ddc78c190f5515aa1bcd834a7184384175c9aae45e483baa8c8c88e82d2
fetch ui-css/src/wordmark/wordmarkCss.ts d068700a03002a47eb1fd2c9ae1ae89e591e6eea2b6f81034afaf1821183e6de fc45444939685d7cd64e3ee9f1644a8c7c4af74146af556623bb27ec04980415
fetch ui-styleguide/src/contrastRatio.ts e4495355b2a847be5c3bdd633e7b0317d227cc4a82fd975a2684e5ed83ddc0ff
fetch ui-styleguide/src/index.ts 5af0c8c2e5ab0954f600c0452f8d1de98903580b8bf1dd3cfb75383982d2c568 c5aba683f1fe6cdb919d750cd85edc7872225311b186981ab212bfe6a6098140
fetch ui-styleguide/src/mixColors.ts 201acb0c1a7a0aaf6f80fae5c9c95167d422ded7c34c4d7ce3241c744d107905
fetch ui-styleguide/src/paletteThemeCss.ts 8800bd31c3c915d1248af3226b56826c6517931dbdf86829258b20436f7b02ae
fetch ui-styleguide/src/rgbChannels.ts 89df4bd63c68358bae7574b49ac6637bfb08890ec6e7aa3cf0388178699b83f2
fetch ui-styleguide/src/serializeThemeVariant.ts bed340855b00bde341e2a66ee021c36493da2c0bef11ca474fea03e6e00878b3 305924dd3fdab4ee12c8dedd2f1d9e89c12ecbe48ecc972042c7682df58662a0
fetch ui-styleguide/src/standaloneThemeCss.ts d7b3458d00451e0431c920ebf27e6656506494cff8a248a9faedd6a446730b89
fetch ui-styleguide/src/themeRegistry.ts f6928f88be019ccb072c104e6c345490cc8e0424221502983312df76e069f53c
fetch ui-styleguide/src/themeTokens.ts ecad1e0e91625ae64b595b0837110a46f45be854531a513b8e1ebbb7109172a5 51a1453c2eaa2adbee20e4d6c1904150e725c738fb8544c6f99d959ea5ebeb41
fetch ui-styleguide/src/themes/paper.ts 17ef6f37228ad60ab592232a5aef06728f3e85f33006a2317ade2e668b65390b 16773c66c06c8c5655fe75aa105c2bec5ff4d5aec6b76de0b2901f35ee8f766a

for name in gui smithers; do
  root="$work/$name"
  # Resolve the bare styleguide import to the matching producer.
  echo '{"name":"@smthrs/ui-styleguide","type":"module","exports":"./ui-styleguide/src/index.ts"}' >"$root/package.json"

  # Only the React-free pure function is needed from the JSX caller.
  {
    echo 'import { workflowUiThemeCss } from "./ui-styleguide/src/index.ts";'
    echo 'import { uiCss as smithersUiCss } from "./ui-css/src/index.ts";'
    sed -n '/^export type SmithersUiStylesProps = {$/,/^};$/p; /^export function composeSmithersUiStyles(/,/^}$/p' "$root/src/styles.tsx"
  } >"$root/compose.ts"

  # A second evaluation leaves token references in the component blocks.
  # The unmodified public package remains the oracle for the final CSS.
  cp -R "$root/ui-css" "$root/templates"
  cat >"$root/templates/src/tokens.ts" <<'TS'
import { tokens as original } from "../../ui-css/src/tokens.ts";
export const tokens = Object.fromEntries(Object.keys(original).map(k => [k, "${t." + k + "}"]));
TS
done
# Only replace the disposable reference tree after all inputs pass.
# A file removed from the manifest must not survive from an older run.
rm -rf -- reference
mv "$work" reference
