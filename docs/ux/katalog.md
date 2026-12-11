# Catalog layout

Screens follow the original point-of-sale app (colors, components, screen text). Data is made up and kept in memory only.

```
Fondasi        Warna, Teks uang, Ukuran
Komponen       Tombol, Isian, Banner, Keadaan layar, Dialog dan pesan, Struk
Layar          Login, Jual, Keranjang, Bayar, Transaksi tersimpan, Produk, Laporan
Alur terhubung Login, jual, keranjang, bayar, struk
```

All screens share one set of sample data (`apps/app/lib/demo/demo_store.dart`) and one theme, so a sale changes stock
and the report. Use the Viewport option to preview phone and desktop sizes.
