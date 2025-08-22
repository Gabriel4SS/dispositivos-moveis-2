// api.js
const express = require('express');
const cors = require('cors');
const fs = require('fs');

const app = express();
app.use(cors());
app.use(express.json());

// 👇 arquivo onde as tarefas serão armazenadas
const FILE = 'tarefas.json';

function readData() {
  if (!fs.existsSync(FILE)) fs.writeFileSync(FILE, '[]');
  return JSON.parse(fs.readFileSync(FILE));
}

function writeData(data) {
  fs.writeFileSync(FILE, JSON.stringify(data));
}

app.get('/tarefas', (req, res) => {
  res.json(readData());
});

app.post('/tarefas', (req, res) => {
  const tarefas = readData();
  tarefas.push(req.body);
  writeData(tarefas);
  res.json({ message: 'Tarefa adicionada!' });
});

app.put('/tarefas/:id', (req, res) => {
  let tarefas = readData();
  const id = parseInt(req.params.id, 10);
  tarefas[id] = { ...tarefas[id], ...req.body };
  writeData(tarefas);
  res.json({ message: 'Tarefa atualizada!' });
});

app.delete('/tarefas/:id', (req, res) => {
  let tarefas = readData();
  const id = parseInt(req.params.id, 10);
  tarefas.splice(id, 1);
  writeData(tarefas);
  res.json({ message: 'Tarefa deletada!' });
});

app.listen(3000, () => console.log('API rodando na porta 3000'));
