from tornado.web import URLSpec as Url

from syntopicon.handlers.topics import ManyTopicsHandler
from syntopicon.handlers.topic import OneTopicHandler
from syntopicon.handlers.topic_intro import TopicIntroHandler


topic_route = [
    Url(
        pattern=r'/v1/topics/([0-9]+)/introduction/?$',
        handler=TopicIntroHandler,
        name='Topic Introduction Handler'
    ),
    Url(
        pattern=r'/v1/topics/([0-9]+)/?$',
        handler=OneTopicHandler,
        name='Topic Handler'
    ),
    Url(
        pattern=r'/v1/topics/?$',
        handler=ManyTopicsHandler,
        name='Topics Handler'
    )
]
