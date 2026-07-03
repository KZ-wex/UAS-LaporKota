const express = require('express');
const cors = require('cors');
const app = express();
const port = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

let laporan = [
    // ... (data awal tidak berubah)
];
let nextId = 4;

app.get('/laporan', (req, res) => {
    res.json(laporan);
});

// --- DIPERBARUI: Menerima dan menyimpan imageUrl ---
app.post('/laporan', (req, res) => {
    // Ambil imageUrl dari body request
    const { judul, deskripsi, kategori, status, imageUrl } = req.body;

    if (!judul || !deskripsi) {
        return res.status(400).json({ message: 'Judul dan deskripsi wajib diisi' });
    }

    const newLaporan = {
        id: nextId++,
        judul,
        deskripsi,
        kategori: kategori || 'Umum',
        status: status || 'Baru',
        imageUrl: imageUrl || null // Simpan imageUrl, atau null jika tidak ada
    };

    laporan.unshift(newLaporan); // Gunakan unshift agar data baru ada di paling atas
    console.log("Laporan baru ditambahkan:", newLaporan);
    res.status(201).json(newLaporan);
});

app.delete('/laporan/:id', (req, res) => {
    // ... (tidak ada perubahan)
});

app.listen(port, () => {
    console.log(`Server listening on port ${port}`)
});
