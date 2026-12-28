import express, { Application, Request, Response } from 'express';
import cors from 'cors';
import helmet from 'helmet';
import cookieParser from 'cookie-parser';

import authRoutes from './routes/auth.routes';
import userRoutes from './routes/user.routes';
import branchRoutes from './routes/branch.routes';
import branchSettingsRoutes from './routes/branchSettings.routes';
import memberRoutes from './routes/member.routes';
import membershipPlanRoutes from './routes/membershipPlan.routes';
import membershipRoutes from './routes/membership.routes';
import attendanceRoutes from './routes/attendance.routes';
import paymentRoutes from './routes/payment.routes';
import invoiceRoutes from './routes/invoice.routes';
import refundRoutes from './routes/refund.routes';
import receptionRoutes from './routes/reception.routes';
import workoutRoutes from './routes/workout.routes';
import dietRoutes from './routes/diet.routes';
import trainerSessionRoutes from './routes/trainerSession.routes';
import fitnessProgressRoutes from './routes/fitnessProgress.routes';


const app: Application = express();

app.use(helmet());

app.use(
  cors({
    origin: [
      'http://localhost:5173',
      'http://localhost:5174',
      'http://localhost:5175',
    ],
    credentials: true,
  }),
);

app.use(express.json());
app.use(cookieParser());

app.get('/api/health', (_req: Request, res: Response) => {
  res.status(200).json({
    success: true,
    message: 'Server is running',
    timestamp: new Date().toISOString(),
  });
});

app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/branches', branchRoutes);
app.use('/api/branches', branchSettingsRoutes);
app.use('/api/members', memberRoutes);
app.use('/api/membership-plans', membershipPlanRoutes);
app.use('/api/memberships', membershipRoutes);
app.use('/api/attendance', attendanceRoutes);
app.use('/api/payments', paymentRoutes);
app.use('/api/invoices', invoiceRoutes);
app.use('/api/refunds', refundRoutes);
app.use('/api/reception', receptionRoutes);
app.use('/api/workouts', workoutRoutes);
app.use('/api/diets', dietRoutes);
app.use('/api/trainer-sessions', trainerSessionRoutes);
app.use('/api/fitness-progress', fitnessProgressRoutes);

export default app;