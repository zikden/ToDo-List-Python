import datetime

from domian.entities.base import UUIDModelBase


class TasksEnities(UUIDModelBase):
    title: str
    discription: str
    create_at: datetime
    date_complete: datetime
    is_complete: bool
