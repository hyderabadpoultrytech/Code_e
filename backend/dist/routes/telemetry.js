"use strict";
var __awaiter = (this && this.__awaiter) || function (thisArg, _arguments, P, generator) {
    function adopt(value) { return value instanceof P ? value : new P(function (resolve) { resolve(value); }); }
    return new (P || (P = Promise))(function (resolve, reject) {
        function fulfilled(value) { try { step(generator.next(value)); } catch (e) { reject(e); } }
        function rejected(value) { try { step(generator["throw"](value)); } catch (e) { reject(e); } }
        function step(result) { result.done ? resolve(result.value) : adopt(result.value).then(fulfilled, rejected); }
        step((generator = generator.apply(thisArg, _arguments || [])).next());
    });
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const pool_1 = require("../db/pool");
const router = (0, express_1.Router)();
// Ingest new telemetry data
router.post('/', (req, res) => __awaiter(void 0, void 0, void 0, function* () {
    const { device_id, temperature, humidity, ammonia_ppm, water_flow_count, audio_rms } = req.body;
    if (!device_id) {
        return res.status(400).json({ error: 'Device ID is required' });
    }
    try {
        // Insert into hypertable
        yield (0, pool_1.query)(`INSERT INTO sensor_data (time, device_id, temperature, humidity, ammonia_ppm, water_flow_count, audio_rms) 
       VALUES (NOW(), $1, $2, $3, $4, $5, $6)`, [device_id, temperature, humidity, ammonia_ppm, water_flow_count, audio_rms]);
        // Update the last_seen status in devices table
        yield (0, pool_1.query)(`UPDATE devices SET last_seen = NOW(), status = 'online' WHERE id = $1`, [device_id]);
        res.status(201).json({ success: true });
    }
    catch (error) {
        console.error('Error inserting telemetry', error);
        res.status(500).json({ error: 'Internal Server Error' });
    }
}));
// Retrieve telemetry for a device (last 100 points)
router.get('/:deviceId', (req, res) => __awaiter(void 0, void 0, void 0, function* () {
    const { deviceId } = req.params;
    const limit = parseInt(req.query.limit) || 100;
    try {
        const result = yield (0, pool_1.query)(`SELECT * FROM sensor_data 
       WHERE device_id = $1 
       ORDER BY time DESC 
       LIMIT $2`, [deviceId, limit]);
        res.json(result.rows);
    }
    catch (error) {
        console.error('Error fetching telemetry', error);
        res.status(500).json({ error: 'Internal Server Error' });
    }
}));
exports.default = router;
