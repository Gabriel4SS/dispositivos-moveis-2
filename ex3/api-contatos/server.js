const express = require('express');
const cors = require('cors');
const fs = require('fs-extra');

const app = express();
app.use(cors());
app.use(express.json());

const FILE = 'contatos.json';

// Funções de leitura e escrita
function readData() {
  if (!fs.existsSync(FILE)) fs.writeFileSync(FILE, '[]');
  return JSON.parse(fs.readFileSync(FILE));
}

function writeData(data) {
  fs.writeFileSync(FILE, JSON.stringify(data, null, 2));
}

// GET todos os contatos
app.get('/contatos', (req, res) => {
  res.json(readData());
});

// POST criar contato
app.post('/contatos', (req, res) => {
  const contatos = readData();
  contatos.push(req.body);
  writeData(contatos);
  res.json({ message: 'Contato adicionado!' });
});

// PUT atualizar contato pelo índice
app.put('/contatos/:id', (req, res) => {
  const contatos = readData();
  const id = parseInt(req.params.id, 10);
  if (id < 0 || id >= contatos.length) return res.status(404).json({ error: 'Contato não encontrado' });
  contatos[id] = { ...contatos[id], ...req.body };
  writeData(contatos);
  res.json({ message: 'Contato atualizado!' });
});

// DELETE contato pelo índice
app.delete('/contatos/:id', (req, res) => {
  const contatos = readData();
  const id = parseInt(req.params.id, 10);
  if (id < 0 || id >= contatos.length) return res.status(404).json({ error: 'Contato não encontrado' });
  contatos.splice(id, 1);
  writeData(contatos);
  res.json({ message: 'Contato deletado!' });
});

app.listen(3001, () => console.log('API de contatos rodando na porta 3001'));
