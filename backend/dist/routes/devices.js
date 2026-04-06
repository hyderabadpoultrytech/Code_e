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
// Get all devices
router.get('/', (req, res) => __awaiter(void 0, void 0, void 0, function* () {
    try {
        const result = yield (0, pool_1.query)('SELECT * FROM devices ORDER BY created_at DESC');
        res.json(result.rows);
    }
    catch (error) {
        console.error('Error fetching devices', error);
        res.status(500).json({ error: 'Internal Server Error' });
    }
}));
// Provision a new device
router.post('/', (req, res) => __awaiter(void 0, void 0, void 0, function* () {
    const { id, farm_id, name } = req.body;
    if (!id) {
        return res.status(400).json({ error: 'Device ID (MAC address) is required' });
    }
    try {
        const result = yield (0, pool_1.query)(`INSERT INTO devices (id, farm_id, name, status) 
       VALUES ($1, $2, $3, 'online') 
       RETURNING *`, [id, farm_id || null, name || 'New ESP32 Device']);
        res.status(201).json(result.rows[0]);
    }
    catch (error) {
        console.error('Error provisioning device', error);
        if (error.code === '23505') { // Unique violation
            return res.status(409).json({ error: 'Device already exists' });
        }
        res.status(500).json({ error: 'Internal Server Error' });
    }
}));
exports.default = router;
