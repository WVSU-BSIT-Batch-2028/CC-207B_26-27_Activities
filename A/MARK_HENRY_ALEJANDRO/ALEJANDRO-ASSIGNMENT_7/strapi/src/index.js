const events = require('./seed-events.json');

const uid = 'api::fair-event.fair-event';
const action = uid + '.find';

module.exports = {
  async bootstrap({ strapi }) {
    const roles = strapi.db.query('plugin::users-permissions.role');
    const permissions = strapi.db.query('plugin::users-permissions.permission');
    const publicRole = await roles.findOne({ where: { type: 'public' } });
    const lookup = { action, role: publicRole.id };
    if (!(await permissions.findOne({ where: lookup }))) {
      await permissions.create({ data: lookup });
    }

    const seedStore = strapi.store({ type: 'core', name: 'unit7' });
    if (await seedStore.get({ key: 'eventsSeeded' })) return;

    const documents = strapi.documents(uid);
    for (const { draft, ...data } of events) {
      const existing = await documents.findFirst({
        filters: { title: data.title, orgId: data.orgId },
      });
      if (!existing) {
        await documents.create({ data, status: draft ? 'draft' : 'published' });
      }
    }
    await seedStore.set({ key: 'eventsSeeded', value: true });
  },
};
