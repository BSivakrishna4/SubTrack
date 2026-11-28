import React, { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import api from '../api/axios';
import StatusBadge from '../components/StatusBadge';
import ExpiryAlert from '../components/ExpiryAlert';
import { CreditCard, RefreshCw, XCircle, Package, ArrowRight, ShieldCheck, TrendingUp, AlertTriangle, Edit3, CheckCircle2 } from 'lucide-react';

export default function Dashboard() {
  const { user } = useAuth();
  const [subscriptions, setSubscriptions] = useState([]);
  const [payments, setPayments] = useState([]);
  const [analytics, setAnalytics] = useState(null);
  const [loading, setLoading] = useState(true);
  const [actionLoading, setActionLoading] = useState(false);
  const [isEditingBudget, setIsEditingBudget] = useState(false);
  const [budgetInput, setBudgetInput] = useState('');
  const [budgetLoading, setBudgetLoading] = useState(false);
  const [budgetSuccess, setBudgetSuccess] = useState(null);
  const [budgetError, setBudgetError] = useState(null);
  const [message, setMessage] = useState(null);
  const [error, setError] = useState(null);

  const fetchDashboardData = async () => {
    if (!user) return;
    setLoading(true);
    try {
      const [subsRes, payRes, analyticsRes] = await Promise.all([
        api.get(`/api/subscriptions/user/${user.userId}`),
        api.get(`/api/payments/user/${user.userId}`),
        api.get(`/api/subscriptions/analytics/${user.userId}`).catch(err => {
          console.warn('Could not load analytics:', err);
          return { data: null };
        })
      ]);
      setSubscriptions(subsRes.data || []);
      setPayments(payRes.data || []);
      if (analyticsRes?.data) {
        setAnalytics(analyticsRes.data);
        if (analyticsRes.data.monthlyBudget > 0) {
          setBudgetInput(analyticsRes.data.monthlyBudget.toString());
        }
      }
    } catch (err) {
      console.error('Failed to load dashboard data:', err);
      setError('Could not connect to SubTrack services via API Gateway.');
    } finally {
      setLoading(false);
    }
  };

  const handleUpdateBudget = async (e) => {
    e.preventDefault();
    const val = parseFloat(budgetInput);
    if (isNaN(val) || val <= 0) {
      setBudgetError('Please enter a valid positive monthly budget amount.');
      return;
    }
    setBudgetLoading(true);
    setBudgetSuccess(null);
    setBudgetError(null);
    try {
      const response = await api.put(`/api/subscriptions/budget/${user.userId}`, { monthlyBudget: val });
      setAnalytics(response.data);
      setBudgetSuccess(`Monthly budget updated to ₹${val.toFixed(2)} successfully!`);
      setIsEditingBudget(false);
      setTimeout(() => setBudgetSuccess(null), 4000);
    } catch (err) {
      setBudgetError(err.response?.data?.message || 'Failed to update monthly budget.');
    } finally {
      setBudgetLoading(false);
    }
  };

  useEffect(() => {
    fetchDashboardData();
  }, [user]);

  // Pick the latest active subscription if multiple exist
  const activeSubs = subscriptions.filter(s => s.status === 'ACTIVE');
  const activeSub = activeSubs.length > 0 ? activeSubs[activeSubs.length - 1] : null;

  const handleRenew = async (subId) => {
    if (!window.confirm('Are you sure you want to process mock payment to renew this subscription?')) return;
    setActionLoading(true);
    setMessage(null);
    setError(null);
    try {
      const response = await api.put(`/api/subscriptions/${subId}/renew`);
      setMessage(`Subscription renewed successfully! New Expiry Date: ${new Date(response.data.expiryDate).toLocaleDateString()}`);
      fetchDashboardData();
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to renew subscription.');
    } finally {
      setActionLoading(false);
    }
  };

  const handleCancel = async (subId) => {
    if (!window.confirm('Are you sure you want to cancel this subscription?')) return;
    setActionLoading(true);
    setMessage(null);
    setError(null);
    try {
      await api.put(`/api/subscriptions/${subId}/cancel`);
      setMessage('Subscription cancelled successfully.');
      fetchDashboardData();
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to cancel subscription.');
    } finally {
      setActionLoading(false);
    }
  };

  if (loading) {
    return (
      <div style={{ textAlign: 'center', padding: '80px 0', color: 'var(--text-secondary)' }}>
        <RefreshCw className="spin" size={36} style={{ marginBottom: '16px', color: 'var(--accent-cyan)' }} />
        <p style={{ fontSize: '1rem', fontWeight: 600 }}>Loading SubTrack Dashboard...</p>
      </div>
    );
  }

  return (
    <div style={{ maxWidth: '1120px', margin: '0 auto', padding: '24px 20px' }}>

      {/* Top Header & Role Badge */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '16px', marginBottom: '22px' }}>
        <div>
          <h1 style={{ fontSize: '1.85rem', fontWeight: 900, letterSpacing: '-0.02em', color: 'var(--text-heading)' }}>
            Welcome Back, <span style={{ color: 'var(--accent-cyan)' }}>{user?.name}</span> 👋
          </h1>
          <p style={{ color: 'var(--text-secondary)', fontSize: '0.95rem', marginTop: '4px' }}>
            Manage your subscription lifecycle, recurring billing, and payment records.
          </p>
        </div>

        <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
          <span style={{ padding: '6px 16px', borderRadius: '9999px', background: 'rgba(2, 132, 199, 0.1)', border: '1px solid var(--border-glow)', color: 'var(--accent-cyan)', fontSize: '0.8rem', fontWeight: 700 }}>
            Account Role: {user?.role === 'ADMIN' ? '🛡️ System Administrator' : '👤 Regular User'}
          </span>
        </div>
      </div>

      {message && <div className="alert alert-success" style={{ marginBottom: '24px' }}>{message}</div>}
      {error && <div className="alert alert-error" style={{ marginBottom: '24px' }}>{error}</div>}

      {/* Monthly Spending Analytics & Budget Card */}
      <div className="glass-card" style={{ borderLeft: '4px solid #6366f1', padding: '24px', marginBottom: '28px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px', marginBottom: '20px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
            <div style={{ padding: '8px', background: 'rgba(99, 102, 241, 0.15)', borderRadius: '10px', color: '#818cf8', display: 'flex' }}>
              <TrendingUp size={22} />
            </div>
            <div>
              <h2 style={{ fontSize: '1.25rem', fontWeight: 800, color: 'var(--text-heading)', margin: 0 }}>
                Monthly Spending Analytics
              </h2>
              <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>
                Real-time recurring cost calculations & monthly budget tracking
              </span>
            </div>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
            <span style={{ fontSize: '0.8rem', padding: '4px 12px', borderRadius: '9999px', background: 'rgba(255, 255, 255, 0.05)', color: 'var(--text-secondary)', border: '1px solid var(--border-color)', fontWeight: 600 }}>
              {analytics?.activeSubscriptionsCount || activeSubs.length} Active Plan(s)
            </span>
            <button
              onClick={() => { setIsEditingBudget(!isEditingBudget); setBudgetError(null); }}
              className="btn btn-secondary"
              style={{ padding: '6px 14px', fontSize: '0.85rem', display: 'flex', alignItems: 'center', gap: '6px' }}
            >
              <Edit3 size={14} />
              <span>{analytics?.monthlyBudget > 0 ? 'Edit Budget' : 'Set Budget'}</span>
            </button>
          </div>
        </div>

        {budgetSuccess && (
          <div className="alert alert-success" style={{ padding: '8px 14px', fontSize: '0.85rem', marginBottom: '16px' }}>
            {budgetSuccess}
          </div>
        )}

        {/* Inline Edit Budget Form */}
        {isEditingBudget && (
          <form onSubmit={handleUpdateBudget} style={{ background: 'var(--bg-surface)', padding: '16px', borderRadius: '12px', border: '1px solid var(--border-color)', marginBottom: '20px' }}>
            <div style={{ fontSize: '0.9rem', fontWeight: 700, color: 'var(--text-heading)', marginBottom: '8px' }}>
              Configure Monthly Spending Budget
            </div>
            <div style={{ display: 'flex', gap: '10px', flexWrap: 'wrap', alignItems: 'center' }}>
              <div style={{ position: 'relative', flex: '1', minWidth: '180px' }}>
                <span style={{ position: 'absolute', left: '12px', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-muted)', fontWeight: 700 }}>₹</span>
                <input
                  type="number"
                  step="10"
                  min="1"
                  value={budgetInput}
                  onChange={(e) => setBudgetInput(e.target.value)}
                  placeholder="e.g. 1000"
                  style={{ width: '100%', padding: '8px 12px 8px 28px', borderRadius: '8px', background: 'var(--bg-card)', border: '1px solid var(--border-color)', color: 'var(--text-heading)', fontSize: '0.95rem' }}
                  required
                />
              </div>
              <button type="submit" disabled={budgetLoading} className="btn btn-electric" style={{ padding: '8px 18px', fontSize: '0.85rem' }}>
                {budgetLoading ? 'Saving...' : 'Save Budget'}
              </button>
              <button type="button" onClick={() => setIsEditingBudget(false)} className="btn btn-secondary" style={{ padding: '8px 14px', fontSize: '0.85rem' }}>
                Cancel
              </button>
            </div>
            {budgetError && (
              <div style={{ color: '#ef4444', fontSize: '0.8rem', marginTop: '8px', fontWeight: 600 }}>
                {budgetError}
              </div>
            )}
          </form>
        )}

        {/* 3 Metric Cards Grid */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '16px', marginBottom: '20px' }}>
          <div style={{ padding: '16px', background: 'var(--bg-surface)', borderRadius: '12px', border: '1px solid var(--border-color)' }}>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', textTransform: 'uppercase', fontWeight: 700 }}>
              Total Monthly Spend
            </div>
            <div style={{ fontSize: '1.65rem', fontWeight: 900, color: 'var(--accent-cyan)', marginTop: '4px' }}>
              ₹{analytics?.monthlySpend != null ? Number(analytics.monthlySpend).toFixed(2) : '0.00'}
              <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', fontWeight: 400, marginLeft: '4px' }}>/ month</span>
            </div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '2px' }}>
              Normalized for all active plans
            </div>
          </div>

          <div style={{ padding: '16px', background: 'var(--bg-surface)', borderRadius: '12px', border: '1px solid var(--border-color)' }}>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', textTransform: 'uppercase', fontWeight: 700 }}>
              Projected Annual Spend
            </div>
            <div style={{ fontSize: '1.65rem', fontWeight: 900, color: 'var(--text-heading)', marginTop: '4px' }}>
              ₹{analytics?.annualProjection != null ? Number(analytics.annualProjection).toFixed(2) : '0.00'}
              <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', fontWeight: 400, marginLeft: '4px' }}>/ year</span>
            </div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '2px' }}>
              Monthly spend × 12 projection
            </div>
          </div>

          <div style={{ padding: '16px', background: 'var(--bg-surface)', borderRadius: '12px', border: '1px solid var(--border-color)' }}>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', textTransform: 'uppercase', fontWeight: 700 }}>
              Monthly Budget
            </div>
            <div style={{ fontSize: '1.65rem', fontWeight: 900, color: analytics?.overBudget ? '#ef4444' : 'var(--text-heading)', marginTop: '4px' }}>
              {analytics?.monthlyBudget > 0 ? `₹${Number(analytics.monthlyBudget).toFixed(2)}` : 'Not Set'}
            </div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '2px' }}>
              {analytics?.monthlyBudget > 0 ? (analytics.overBudget ? 'Exceeded current limit' : 'Within budget threshold') : 'Click Set Budget to configure'}
            </div>
          </div>
        </div>

        {/* Budget Progress Bar & Warning Banner */}
        {analytics?.monthlyBudget > 0 ? (
          <div>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '0.85rem', marginBottom: '6px' }}>
              <span style={{ fontWeight: 700, color: 'var(--text-heading)' }}>
                Budget Utilization: <span style={{ color: analytics.overBudget ? '#ef4444' : (analytics.budgetUsedPercentage > 75 ? '#f59e0b' : '#10b981') }}>{analytics.budgetUsedPercentage}%</span>
              </span>
              <span style={{ fontSize: '0.8rem', fontWeight: 600, color: analytics.overBudget ? '#ef4444' : 'var(--text-secondary)' }}>
                {analytics.overBudget ? (
                  `⚠️ Exceeded by ₹${Math.abs(Number(analytics.remainingBudget)).toFixed(2)}`
                ) : (
                  `₹${Number(analytics.remainingBudget).toFixed(2)} remaining this month`
                )}
              </span>
            </div>

            {/* Progress Track */}
            <div style={{ width: '100%', height: '10px', background: 'rgba(255, 255, 255, 0.08)', borderRadius: '9999px', overflow: 'hidden' }}>
              <div
                style={{
                  height: '100%',
                  width: `${Math.min(analytics.budgetUsedPercentage || 0, 100)}%`,
                  background: analytics.overBudget ? 'linear-gradient(90deg, #f87171, #ef4444)' : (analytics.budgetUsedPercentage > 75 ? 'linear-gradient(90deg, #fbbf24, #f59e0b)' : 'linear-gradient(90deg, #34d399, #10b981)'),
                  borderRadius: '9999px',
                  transition: 'width 0.5s ease-in-out'
                }}
              />
            </div>

            {/* Over-Budget Warning Box */}
            {analytics.overBudget && (
              <div style={{ display: 'flex', alignItems: 'center', gap: '10px', padding: '12px 16px', background: 'rgba(239, 68, 68, 0.12)', border: '1px solid rgba(239, 68, 68, 0.3)', borderRadius: '10px', marginTop: '14px', color: '#fca5a5', fontSize: '0.85rem' }}>
                <AlertTriangle size={18} style={{ color: '#ef4444', flexShrink: 0 }} />
                <span>
                  <strong>Budget Alert:</strong> Your recurring monthly subscription spend (₹{Number(analytics.monthlySpend).toFixed(2)}) has exceeded your set budget of ₹{Number(analytics.monthlyBudget).toFixed(2)} by ₹{Math.abs(Number(analytics.remainingBudget)).toFixed(2)}. Consider cancelling unused services or adjusting your monthly budget.
                </span>
              </div>
            )}
          </div>
        ) : (
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '12px 16px', background: 'rgba(99, 102, 241, 0.08)', border: '1px dashed rgba(99, 102, 241, 0.3)', borderRadius: '10px', fontSize: '0.85rem', color: 'var(--text-secondary)' }}>
            <span>💡 <strong>Tip:</strong> Set a monthly budget to unlock spending limit tracking and automated over-budget warnings.</span>
            <button
              onClick={() => { setIsEditingBudget(true); setBudgetError(null); }}
              className="btn btn-secondary"
              style={{ padding: '4px 12px', fontSize: '0.8rem' }}
            >
              Set Budget Now
            </button>
          </div>
        )}
      </div>

      {/* Active Subscription Overview Card */}
      {activeSub ? (
        <div style={{ marginBottom: '32px' }}>
          <ExpiryAlert expiryDate={activeSub.expiryDate} />

          <div className="glass-card" style={{ borderLeft: '4px solid var(--accent-cyan)', padding: '28px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: '16px', marginBottom: '20px' }}>
              <div>
                <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '8px' }}>
                  <Package size={24} style={{ color: 'var(--accent-cyan)' }} />
                  <h2 style={{ fontSize: '1.5rem', fontWeight: 800, color: 'var(--text-heading)' }}>
                    {activeSub.plan?.name || 'Active Subscription Plan'}
                  </h2>
                  <StatusBadge status={activeSub.status} />
                </div>
                <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem' }}>
                  {activeSub.plan?.description || 'Active subscription tier'}
                </p>
              </div>

              <div style={{ textAlign: 'right' }}>
                <div style={{ fontSize: '2rem', fontWeight: 900, color: 'var(--text-heading)' }}>
                  {activeSub.plan?.price != null ? `₹${activeSub.plan.price}` : ''}{' '}
                  <span style={{ fontSize: '0.9rem', color: 'var(--text-secondary)', fontWeight: 400 }}>
                    {activeSub.plan?.durationDays ? `/ ${activeSub.plan.durationDays} days` : ''}
                  </span>
                </div>
                <div style={{ fontSize: '0.8rem', color: 'var(--accent-cyan)', fontWeight: 600, marginTop: '2px' }}>
                  Microservices Sub ID: #{activeSub.id}
                </div>
              </div>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '16px', padding: '16px', background: 'var(--bg-surface)', borderRadius: '12px', border: '1px solid var(--border-color)', marginBottom: '24px' }}>
              <div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', textTransform: 'uppercase', fontWeight: 700 }}>Activation Date</div>
                <div style={{ fontSize: '0.95rem', fontWeight: 700, marginTop: '2px', color: 'var(--text-heading)' }}>
                  {new Date(activeSub.startDate).toLocaleDateString()}
                </div>
              </div>

              <div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', textTransform: 'uppercase', fontWeight: 700 }}>Expiration Date</div>
                <div style={{ fontSize: '0.95rem', fontWeight: 700, marginTop: '2px', color: 'var(--accent-cyan)' }}>
                  {new Date(activeSub.expiryDate).toLocaleDateString()}
                </div>
              </div>

              <div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', textTransform: 'uppercase', fontWeight: 700 }}>Payment Status</div>
                <div style={{ fontSize: '0.95rem', fontWeight: 700, marginTop: '2px', color: '#10b981', display: 'flex', alignItems: 'center', gap: '6px' }}>
                  <ShieldCheck size={16} /> Verified via Gateway
                </div>
              </div>
            </div>

            {/* Action Buttons */}
            <div style={{ display: 'flex', gap: '12px', flexWrap: 'wrap' }}>
              {activeSub.status === 'ACTIVE' && (
                <>
                  <button
                    onClick={() => handleRenew(activeSub.id)}
                    className="btn btn-electric"
                    disabled={actionLoading}
                    style={{ padding: '10px 22px' }}
                  >
                    <RefreshCw size={16} className={actionLoading ? 'spin' : ''} />
                    <span>Renew Subscription</span>
                  </button>

                  <button
                    onClick={() => handleCancel(activeSub.id)}
                    className="btn btn-outline-blue"
                    disabled={actionLoading}
                    style={{ padding: '10px 22px', borderColor: 'rgba(239, 68, 68, 0.6)', color: '#ef4444' }}
                  >
                    <XCircle size={16} />
                    <span>Cancel Subscription</span>
                  </button>
                </>
              )}

              <Link to="/plans" className="btn btn-outline-blue" style={{ padding: '10px 22px' }}>
                <Package size={16} /> Change / Upgrade Plan
              </Link>
            </div>
          </div>
        </div>
      ) : (
        <div
          className="glass-card"
          style={{
            textAlign: 'center',
            padding: '32px 20px',
            marginBottom: '24px',
            borderRadius: '16px',
            border: '1px solid var(--border-color)',
            background: 'var(--bg-card)'
          }}
        >
          <div
            style={{
              width: '48px',
              height: '48px',
              borderRadius: '12px',
              background: 'rgba(2, 132, 199, 0.12)',
              border: '1px solid var(--border-glow)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              margin: '0 auto 12px auto'
            }}
          >
            <Package size={24} style={{ color: 'var(--accent-cyan)' }} />
          </div>

          <h3 style={{ fontSize: '1.25rem', fontWeight: 800, color: 'var(--text-heading)', letterSpacing: '-0.01em' }}>
            No Active Subscription Found
          </h3>

          <p style={{ color: 'var(--text-secondary)', fontSize: '0.88rem', maxWidth: '480px', margin: '6px auto 18px auto', lineHeight: '1.5' }}>
            {user?.role === 'ADMIN'
              ? 'Your administrator account currently has no active subscription. You can activate a plan to test lifecycle tracking or manage plan offerings in the Admin Portal.'
              : 'You do not have an active subscription plan right now. Choose a flexible plan from our catalog to start tracking your lifecycle.'}
          </p>

          <div style={{ display: 'inline-flex', gap: '10px', alignItems: 'center', flexWrap: 'wrap', justifyContent: 'center' }}>
            <Link to="/plans" className="btn btn-electric" style={{ padding: '9px 22px', fontSize: '0.85rem' }}>
              Browse Available Plans <ArrowRight size={14} />
            </Link>
            {user?.role === 'ADMIN' && (
              <Link
                to="/admin/plans"
                className="btn btn-secondary"
                style={{
                  padding: '9px 22px',
                  fontSize: '0.85rem'
                }}
              >
                Open Admin Plan Manager
              </Link>
            )}
          </div>
        </div>
      )}

      {/* Payment History Log */}
      <div className="glass-card">
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '20px' }}>
          <h3 style={{ fontSize: '1.2rem', fontWeight: 800, color: 'var(--text-heading)', display: 'flex', alignItems: 'center', gap: '8px' }}>
            <CreditCard size={20} style={{ color: 'var(--accent-cyan)' }} /> Recent Payment Transactions
          </h3>
          <Link to="/subscriptions" style={{ fontSize: '0.82rem', color: 'var(--accent-cyan)', fontWeight: 700, textDecoration: 'underline' }}>
            View Full History →
          </Link>
        </div>

        {payments.length > 0 ? (
          <div style={{ overflowX: 'auto' }}>
            <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left', fontSize: '0.88rem' }}>
              <thead>
                <tr style={{ borderBottom: '1px solid var(--border-color)', color: 'var(--text-secondary)' }}>
                  <th style={{ padding: '12px' }}>Txn Reference</th>
                  <th style={{ padding: '12px' }}>Amount</th>
                  <th style={{ padding: '12px' }}>Status</th>
                  <th style={{ padding: '12px' }}>Timestamp</th>
                </tr>
              </thead>
              <tbody>
                {payments.slice(0, 5).map(p => (
                  <tr key={p.paymentId} style={{ borderBottom: '1px solid var(--border-subtle)' }}>
                    <td style={{ padding: '12px', fontFamily: 'monospace', color: 'var(--accent-cyan)', fontWeight: 700 }}>
                      {p.transactionReference}
                    </td>
                    <td style={{ padding: '12px', fontWeight: 700, color: 'var(--text-heading)' }}>
                      ₹{p.amount}
                    </td>
                    <td style={{ padding: '12px' }}>
                      <span className={`badge ${p.status === 'SUCCESS' ? 'badge-active' : 'badge-cancelled'}`}>
                        {p.status}
                      </span>
                    </td>
                    <td style={{ padding: '12px', color: 'var(--text-secondary)' }}>
                      {new Date(p.paymentDate).toLocaleString()}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : (
          <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', textAlign: 'center', padding: '20px 0' }}>
            No payment transaction logs available yet.
          </p>
        )}
      </div>

    </div>
  );
}
