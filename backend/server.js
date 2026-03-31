const express = require('express');
const cors = require('cors');

const app = express();
const port = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());
app.put('/api/profile', (req, res) => {
  const { name, title } = req.body || {};

  if (typeof name !== 'string' || typeof title !== 'string') {
    return res.status(400).json({ message: 'name and title are required strings' });
  }

  profile.name = name;
  profile.title = title;

  console.log('[/api/profile] updated to:', profile);
  res.json(profile);
});
// Simple in-memory profile data – this could later
// be replaced with a database.

app.get('/api/profile', (req, res) => {
  console.log('[/api/profile] hit at', new Date().toISOString());
  res.json(profile);
});

const profile = {
  name: 'Alex Hamilton',
  title: 'Frontend Enthusiast',
  projects: 12,
  followers: 1200,
  rating: 4.8,
  menu: [
    { icon: 'settings', title: 'Account Settings' },
    { icon: 'notifications', title: 'Notifications' },
    { icon: 'help', title: 'Support' },
    { icon: 'privacy', title: 'Privacy & Security' },
  ],
};

app.get('/api/profile', (req, res) => {
  console.log('[/api/profile] hit at', new Date().toISOString());
  res.json(profile);
});

app.listen(port, () => {
  console.log(`Profile backend listening on http://localhost:${port}`);
});





