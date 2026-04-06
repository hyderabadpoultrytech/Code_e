import { Router, Request, Response } from 'express';
import { query } from '../db/pool';

const router = Router();

// Ingest new telemetry data
router.post('/', async (req: Request, res: Response) => {
  const { device_id, temperature, humidity, ammonia_ppm, water_flow_count, audio_rms } = req.body;
  if (!device_id) {
    return res.status(400).json({ error: 'Device ID is required' });
  }

  try {
    // Insert into hypertable
    await query(
      `INSERT INTO sensor_data (time, device_id, temperature, humidity, ammonia_ppm, water_flow_count, audio_rms) 
       VALUES (NOW(), $1, $2, $3, $4, $5, $6)`,
      [device_id, temperature, humidity, ammonia_ppm, water_flow_count, audio_rms]
    );

    // Update the last_seen status in devices table
    await query(
      `UPDATE devices SET last_seen = NOW(), status = 'online' WHERE id = $1`,
      [device_id]
    );

    res.status(201).json({ success: true });
  } catch (error) {
    console.error('Error inserting telemetry', error);
    res.status(500).json({ error: 'Internal Server Error' });
  }
});

// Retrieve telemetry for a device (last 100 points)
router.get('/:deviceId', async (req: Request, res: Response) => {
  const { deviceId } = req.params;
  const limit = parseInt(req.query.limit as string) || 100;

  try {
    const result = await query(
      `SELECT * FROM sensor_data 
       WHERE device_id = $1 
       ORDER BY time DESC 
       LIMIT $2`,
      [deviceId, limit]
    );
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching telemetry', error);
    res.status(500).json({ error: 'Internal Server Error' });
  }
});

export default router;
