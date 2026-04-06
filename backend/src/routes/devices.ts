import { Router, Request, Response } from 'express';
import { query } from '../db/pool';

const router = Router();

// Get all devices
router.get('/', async (req: Request, res: Response) => {
  try {
    const result = await query('SELECT * FROM devices ORDER BY created_at DESC');
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching devices', error);
    res.status(500).json({ error: 'Internal Server Error' });
  }
});

// Provision a new device
router.post('/', async (req: Request, res: Response) => {
  const { id, farm_id, name } = req.body;
  if (!id) {
    return res.status(400).json({ error: 'Device ID (MAC address) is required' });
  }

  try {
    const result = await query(
      `INSERT INTO devices (id, farm_id, name, status) 
       VALUES ($1, $2, $3, 'online') 
       RETURNING *`,
      [id, farm_id || null, name || 'New ESP32 Device']
    );
    res.status(201).json(result.rows[0]);
  } catch (error: any) {
    console.error('Error provisioning device', error);
    if (error.code === '23505') { // Unique violation
      return res.status(409).json({ error: 'Device already exists' });
    }
    res.status(500).json({ error: 'Internal Server Error' });
  }
});

export default router;
