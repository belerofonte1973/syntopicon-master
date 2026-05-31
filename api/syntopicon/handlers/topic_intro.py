from sqlalchemy import exc
from syntopicon.handlers.base import BaseHandler
from syntopicon.storage.models.topic import Topic

class TopicIntroHandler(BaseHandler):
    def get(self, topic_id):
        try:
            record = self.db_session.query(Topic).filter(Topic.id == int(topic_id)).first()
            if not record:
                return self.write_error(404, reason='Not found')
            self.write_response({
                'id': record.id,
                'name': record.name,
                'introduction': getattr(record, 'introduction', None) or '',
            })
        except exc.SQLAlchemyError as err:
            self.db_session.rollback()
            self.write_error(500, reason='Database Error', error=list(err.args))
