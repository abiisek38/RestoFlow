import 'dotenv/config';
import Fastify from 'fastify';
import cors from '@fastify/cors';

const app = Fastify({ logger: true, trustProxy: true });
const port = Number(process.env.API_PORT ?? 4000);
const origin = process.env.WEB_ORIGIN ?? 'http://localhost:5173';

await app.register(cors, { origin, credentials: true });
app.get('/health', async () => ({
  status: 'ok',
  service: 'restoflow-api',
  version: '0.1.0',
  timestamp: new Date().toISOString()
}));
app.get('/api/v1', async () => ({ name: 'RestoFlow API', version: 'v1' }));

app.setNotFoundHandler(async (_request, reply) => reply.code(404).send({ error: 'Route not found', code: 'NOT_FOUND' }));
app.setErrorHandler((error, _request, reply) => {
  app.log.error(error);
  reply.code(500).send({ error: 'An unexpected server error occurred', code: 'INTERNAL_ERROR' });
});

try {
  await app.listen({ host: '0.0.0.0', port });
} catch (error) {
  app.log.error(error);
  process.exit(1);
}
