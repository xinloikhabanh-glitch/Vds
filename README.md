# VDS Tool Version Pro

**Admin: Hoang Hieuu**  
**Coder: HgHeius Developer**

Tweak tiện ích hỗ trợ làm Video Star nhanh chóng với giao diện **Liquid Glass** trong suốt.

## Tính năng

### Chính
- **Nhập Lớp** – Hỗ trợ nhập media vào nhiều lớp (Multi-Scene). Layer 3D (text) sẽ yêu cầu nhập text, layer rỗng/màu giữ nguyên.
- **Nhập Nhiều QR** – Nhập QR hàng loạt trong khoảng Scene (Start → End). Hỗ trợ 1 QR lặp lại hoặc nhiều QR khác nhau.
- **Nhập Nhanh QR** – Nhập QR vào đúng 1 khung hình hiện tại. Hỗ trợ cơ chế chuỗi (QR sau lấy media của QR trước).
- **Auto Chia Beat** – Tự động chia beat (stub).
- **Kho Macro** – Lưu & chạy lại macro nhập QR.
- **🔍 Quét & Xuất Hook** – Tự động quét runtime tất cả class/method liên quan Layer, Scene, QR, Export, Media… → copy Clipboard + lưu file `VDSTool_HookDump.txt`.
- **Tối Ưu Chuyển Hóa** (Toggle) – Ép Neural Engine + Metal GPU + P-Cores khi xuất clip.

### Thông Tin
- Coder - HgHeius Developer
- **ZALO LIÊN HỆ** → https://zalo.me/84966674509

## Build

### Yêu cầu
- Theos
- macOS hoặc Linux với Theos toolchain
- iOS SDK ≥ 15.0

### Local
```bash
export THEOS=~/theos
make package
```

### Github Action
Push lên repo → workflow tự build `.deb` và `.dylib`.

## Cài đặt
1. Jailbreak (Dopamine / RootHide / TrollStore + Ellekit / Substrate)
2. Cài file `.deb`
3. Respring
4. Mở **Video Star** → nút tròn **VDS** xuất hiện

## Lưu ý quan trọng

Các chức năng **Nhập Lớp / Nhập Nhiều QR / Nhập Nhanh QR** hiện là **stub**.

**Cách lấy hook nhanh:**
1. Mở Video Star → bấm nút **VDS** → chọn **🔍 Quét & Xuất Hook**
2. Tool sẽ tự quét runtime class + method liên quan
3. Kết quả được copy vào Clipboard + lưu file trong Documents của app
4. Dùng kết quả đó để viết `%hook` chính xác trong `Tweak.xm`

## Liên hệ
Zalo: [84966674509](https://zalo.me/84966674509)
