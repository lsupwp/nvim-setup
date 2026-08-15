# Neovim Keymap & Extension Documentation

> รายการ keymap ทั้งหมดของ extensions ที่ติดตั้งใน config นี้

## สารบัญ extensions

| Extension | ใช้ทำอะไร | Config file |
|---|---|---|
| [lazy.nvim](https://github.com/folke/lazy.nvim) | Plugin manager | `init.lua` |
| [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) | Colorscheme (storm) | `lua/plugins/tokyonight.lua` |
| [nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua) | File explorer | `lua/plugins/nvim-tree.lua` |
| [blink.cmp](https://github.com/saghen/blink.cmp) | Autocomplete | `lua/plugins/blink-cmp.lua` |
| [mason.nvim](https://github.com/mason-org/mason.nvim) | ตัวติดตั้ง LSP servers | `lua/plugins/lsp.lua` |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | LSP client config | `lua/plugins/lsp.lua` |

---

## 1. Leader key

- Leader key = **`<Space>`** (เว้นวรรค)
- ใช้กับ keymap ที่ขึ้นต้นด้วย `<leader>` เช่น `<leader>e` หมายถึงกด `Space` แล้วตามด้วย `e`

---

## 2. nvim-tree.lua (File Explorer)

### เปิด-ปิด

| Keymap | คำอธิบาย |
|---|---|
| `<Space>e` | เปิด/ปิด file explorer (กำหนดเองใน config) |
| `<C-h>` | โฟกัสไปที่ explorer panel (ถ้าปิดอยู่จะเปิดให้อัตโนมัติ) |
| `<C-l>` | โฟกัสกลับไปที่ code panel |

### Keymap ภายในหน้าต่าง tree (ตอน cursor อยู่ใน tree)

#### เปิดไฟล์

| Keymap | คำอธิบาย |
|---|---|
| `<CR>` หรือ `o` | เปิดไฟล์ / ขยายโฟลเดอร์ |
| `<C-v>` | เปิดในแนวตั้ง (vertical split) |
| `<C-x>` | เปิดในแนวนอน (horizontal split) |
| `<C-t>` | เปิดใน tab ใหม่ |
| `<Tab>` | Preview ไฟล์ |
| `<C-e>` | เปิดแทนที่หน้าต่าง tree |
| `O` | เปิดโดยไม่ถาม window picker |
| ดับเบิลคลิกซ้าย | เปิดไฟล์ |
| `<2-RightMouse>` หรือ `<C-]>` | เปลี่ยน root ไปที่โฟลเดอร์ที่ cursor ชี้ |

#### จัดการไฟล์

| Keymap | คำอธิบาย |
|---|---|
| `a` | สร้างไฟล์ / โฟลเดอร์ใหม่ |
| `d` | ลบ (ไป trash bin) |
| `D` | ย้ายไป trash |
| `r` | เปลี่ยนชื่อไฟล์ |
| `e` | เปลี่ยนชื่อเฉพาะ basename |
| `u` | เปลี่ยนชื่อเต็ม path |
| `<C-r>` | เปลี่ยนชื่อโดยไม่ต้องพิมพ์นามสกุล |
| `c` | คัดลอก (copy) |
| `x` | ตัด (cut) |
| `p` | วาง (paste) |
| `gp` | ย้าย (move) |
| `y` | คัดลอกชื่อไฟล์ |
| `Y` | คัดลอก relative path |
| `gy` | คัดลอก absolute path |
| `ge` | คัดลอก basename |
| `.` | รันคำสั่ง shell บน node ที่เลือก |
| `s` | เปิดด้วยโปรแกรมระบบ (xdg-open) |

#### นำทาง

| Keymap | คำอธิบาย |
|---|---|
| `-` | ขึ้นไปโฟลเดอร์แม่ |
| `<BS>` | ปิดโฟลเดอร์ที่เปิดอยู่ |
| `P` | ไปโฟลเดอร์แม่ (ไม่ปิดโฟลเดอร์) |
| `>` / `<` | ไป node ถัดไป / ก่อนหน้า |
| `K` / `J` | ไป node แรก / สุดท้าย |
| `[c` / `]c` | ไป git change ก่อนหน้า / ถัดไป |
| `[e` / `]e` | ไป diagnostic ก่อนหน้า / ถัดไป |

#### อื่น ๆ

| Keymap | คำอธิบาย |
|---|---|
| `R` | รีเฟรช tree |
| `E` / `W` | ขยายทั้งหมด / ย่อทั้งหมด |
| `H` | เปิด-ปิดการแสดง dotfiles (`.git` เป็นต้น) |
| `I` | เปิด-ปิดการแสดงไฟล์ที่ git ignore |
| `f` | เริ่ม live filter (พิมพ์เพื่อค้นหา) |
| `F` | ล้าง live filter |
| `S` | ค้นหา node ใน tree |
| `g?` | เปิดหน้าช่วยเหลือ keymap ทั้งหมดใน tree |
| `q` | ปิด tree |

> หมายเหตุ: keymap ของ nvim-tree เป็นค่า default ของตัว plugin เอง

---

## 3. blink.cmp (Autocomplete)

ใช้ keymap preset `default` ของ blink.cmp v1

| Keymap | โหมด | คำอธิบาย |
|---|---|---|
| `<C-space>` | insert | เปิดเมนู completion / สลับแสดง documentation |
| `<C-y>` | insert | เลือกและยอมรับ item ที่เลือก |
| `<C-e>` | insert | ยกเลิก / ปิดเมนู |
| `<C-n>` / `<Down>` | insert | เลือก item ถัดไป |
| `<C-p>` / `<Up>` | insert | เลือก item ก่อนหน้า |
| `<C-f>` / `<C-b>` | insert | เลื่อน documentation ลง / ขึ้น |
| `<Tab>` | insert | ข้ามไป placeholder ถัดไปใน snippet (ถ้าไม่มีก็ทำตามปกติ) |
| `<S-Tab>` | insert | ย้อนกลับ placeholder ใน snippet |
| `<C-k>` | insert | เปิด/ปิด signature help |

### แหล่งที่มาของ completion (sources)

- **lsp** — จาก language server (หลัก)
- **path** — เส้นทางไฟล์/โฟลเดอร์
- **snippets** — snippet จาก friendly-snippets
- **buffer** — คำที่เคยพิมพ์ใน buffer

---

## 4. LSP keymaps (ตอน server attach กับไฟล์)

Keymap เหล่านี้กำหนดเองใน `lua/plugins/lsp.lua` จะใช้งานได้เมื่อไฟล์ที่เปิดอยู่มี language server รองรับ

| Keymap | คำอธิบาย |
|---|---|
| `K` | แสดง hover documentation |
| `gd` | ไปยัง definition |
| `gD` | ไปยัง declaration |
| `gi` | ไปยัง implementation |
| `gr` | แสดง references ทั้งหมด |
| `<Space>rn` | rename symbol |
| `<Space>ca` | เปิด code actions |
| `<Space>f` | format ไฟล์ |

### Language servers ที่ติดตั้ง

| ภาษา | Server | ชื่อ package (Mason) |
|---|---|---|
| HTML | vscode-html-language-server | `html-lsp` |
| CSS | vscode-css-language-server | `css-lsp` |
| JavaScript / TypeScript / Node.js | typescript-language-server | `typescript-language-server` |
| Python | pyright | `pyright` |
| PHP | intelephense | `intelephense` |
| Dockerfile | dockerfile-language-server | `dockerfile-language-server` |

---

## 5. คำสั่งที่ควรรู้ (Ex commands)

| คำสั่ง | คำอธิบาย |
|---|---|
| `:Lazy` | เปิดหน้าจัดการ plugins (update/install) |
| `:Mason` | เปิดหน้าจัดการ LSP servers / tools |
| `:MasonInstall <ชื่อ>` | ติดตั้ง language server เพิ่ม (เช่น `:MasonInstall lua-language-server`) |
| `:LspInstall <ชื่อ>` | ติดตั้ง server สำหรับภาษาใน buffer ปัจจุบัน |
| `:NvimTreeToggle` | เปิด/ปิด file explorer (เดียวกับ `<Space>e`) |

---

## 6. อื่น ๆ ที่ตั้งค่าใน `init.lua`

- `:set number` + `relativenumber` — แสดงหมายเลขบรรทัด
- `tabstop` / `shiftwidth` = 4 — ใช้ space 4 ตัว
- `termguicolors` = on — สี 24-bit
- `mouse` = a — ใช้เมาส์ได้ทุกโหมด
- `swapfile` = off — ไม่สร้าง swap file
- `clipboard` = `unnamedplus` + **OSC52** — การ yank (`y`, `yy`, เลือกแล้วกด `y`) จะคัดลอกไป clipboard ของระบบอัตโนมัติ (ทำงานได้แม้ผ่าน SSH ต้องใช้ terminal ที่รองรับ OSC52 เช่น kitty, alacritty, wezterm, tmux ≥ 3.3a)

---

*เอกสารนี้สร้างจาก keymap จริงของ plugin เวอร์ชันที่ติดตั้ง (nvim-tree.lua, blink.cmp v1.10.2)*
