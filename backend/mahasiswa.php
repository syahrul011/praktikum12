<?php
require_once __DIR__ . '/config.php';

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: http://localhost:3000');
header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'OPTIONS') {
    http_response_code(204);
    exit;
}

function response($data, $status = 200) {
    http_response_code($status);
    echo json_encode($data);
    exit;
}

try {
    $pdo = database();
    $id = (int) ($_GET['id'] ?? 0);

    $data = json_decode(
        file_get_contents('php://input'), true
    ) ?? [];

    switch ($method) {

        // Menampilkan data mahasiswa
        case 'GET':
            if ($id > 0) {
                $stmt = $pdo->prepare(
                    "SELECT * FROM mahasiswa WHERE id = ?"
                );
                $stmt->execute([$id]);
                $row = $stmt->fetch();

                if (!$row) {
                    response(['error' => 'Data tidak ditemukan'], 404);
                }

                response($row);
            }

            $stmt = $pdo->query(
                "SELECT * FROM mahasiswa ORDER BY id DESC"
            );

            response($stmt->fetchAll());
            break;

        // Menambahkan dan mengedit data
        case 'POST':
        case 'PUT':
            $nim = trim($data['nim'] ?? '');
            $nama = trim($data['nama'] ?? '');
            $prodi = trim($data['prodi'] ?? '');
            $semester = filter_var(
                $data['semester'] ?? null,
                FILTER_VALIDATE_INT
            );
            $foto = $data['foto'] ?? null;

            if (
                $nim === '' ||
                $nama === '' ||
                $prodi === '' ||
                $semester === false ||
                $semester < 1 ||
                $semester > 14
            ) {
                response(['error' => 'Data tidak valid'], 400);
            }

            if ($method === 'POST') {
                $stmt = $pdo->prepare(
                    "INSERT INTO mahasiswa
                    (nim, nama, prodi, semester, foto)
                    VALUES (?, ?, ?, ?, ?)"
                );

                $stmt->execute([
                    $nim, $nama, $prodi, $semester, $foto
                ]);

                response([
                    'message' => 'Data berhasil ditambahkan',
                    'id' => (int) $pdo->lastInsertId()
                ], 201);
            }

            if ($id <= 0) {
                response(['error' => 'ID tidak valid'], 400);
            }

            $stmt = $pdo->prepare(
                "SELECT id FROM mahasiswa WHERE id = ?"
            );
            $stmt->execute([$id]);

            if (!$stmt->fetch()) {
                response(['error' => 'Data tidak ditemukan'], 404);
            }

            $stmt = $pdo->prepare(
                "UPDATE mahasiswa
                SET nim=?, nama=?, prodi=?, semester=?, foto=?
                WHERE id=?"
            );

            $stmt->execute([
                $nim, $nama, $prodi, $semester, $foto, $id
            ]);

            response(['message' => 'Data berhasil diubah']);
            break;

        // Mengubah semester
        case 'PATCH':
            $semester = filter_var(
                $data['semester'] ?? null,
                FILTER_VALIDATE_INT
            );

            if (
                $id <= 0 ||
                $semester === false ||
                $semester < 1 ||
                $semester > 14
            ) {
                response(['error' => 'Data tidak valid'], 400);
            }

            $stmt = $pdo->prepare(
                "SELECT id FROM mahasiswa WHERE id = ?"
            );
            $stmt->execute([$id]);

            if (!$stmt->fetch()) {
                response(['error' => 'Data tidak ditemukan'], 404);
            }

            $stmt = $pdo->prepare(
                "UPDATE mahasiswa SET semester=? WHERE id=?"
            );

            $stmt->execute([$semester, $id]);

            response(['message' => 'Semester berhasil diubah']);
            break;

        // Menghapus data mahasiswa
        case 'DELETE':
            if ($id <= 0) {
                response(['error' => 'ID tidak valid'], 400);
            }

            $stmt = $pdo->prepare(
                "DELETE FROM mahasiswa WHERE id=?"
            );

            $stmt->execute([$id]);

            if ($stmt->rowCount() === 0) {
                response(['error' => 'Data tidak ditemukan'], 404);
            }

            http_response_code(204);
            exit;

        default:
            response(['error' => 'Metode tidak diizinkan'], 405);
    }

} catch (PDOException $e) {
    if ($e->getCode() === '23000') {
        response(['error' => 'NIM sudah terdaftar'], 409);
    }

    response(['error' => 'Terjadi kesalahan database'], 500);
}