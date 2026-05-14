create database social_network;
use social_network;

create table users (
    id int primary key auto_increment,
    username varchar(50) not null,
    password varchar(255) not null,
    email varchar(100) unique not null,
    created_at datetime default current_timestamp
);

create table posts (
    id int primary key auto_increment,
    user_id int,
    content text,
    is_deleted boolean default false,
    created_at datetime default current_timestamp,
    foreign key (user_id) references users(id)
    on delete cascade
);

create index idx_posts_created_at
on posts(created_at);

create table likes (
    id int primary key auto_increment,
    user_id int,
    post_id int,
    created_at datetime default current_timestamp,
    foreign key (user_id) references users(id)
    on delete cascade,
    foreign key (post_id) references posts(id)
    on delete cascade
);

create table comments (
    id int primary key auto_increment,
    user_id int,
    post_id int,
    content text,
    created_at datetime default current_timestamp,
    foreign key (user_id) references users(id)
    on delete cascade,
    foreign key (post_id) references posts(id)
    on delete cascade
);

create table friends (
    id int primary key auto_increment,
    user_id int,
    friend_id int,
    status enum('pending','accepted') default 'pending',
    created_at datetime default current_timestamp,
    foreign key (user_id) references users(id)
    on delete cascade,
    foreign key (friend_id) references users(id)
    on delete cascade
);

insert into users(username,password,email)
values
('son','123456','son@gmail.com'),
('minh','123456','minh@gmail.com'),
('anh','123456','anh@gmail.com');

insert into posts(user_id,content)
values
(1,'hello'),
(2,'good morning'),
(3,'mysql');

insert into likes(user_id,post_id)
values
(2,1),
(3,1),
(1,2);

insert into comments(user_id,post_id,content)
values
(2,1,'hay'),
(3,1,'ok'),
(1,2,'dep');

insert into friends(user_id,friend_id,status)
values
(1,2,'accepted'),
(1,3,'accepted'),
(2,3,'pending');

create view view_user_info as
select
    id,
    username,
    email,
    created_at
from users;

create view view_post_statistics as
select
    p.id,
    u.username,
    p.content,
    count(distinct l.id) as likes_count,
    count(distinct c.id) as comments_count
from posts p
left join users u
on p.user_id = u.id
left join likes l
on p.id = l.post_id
left join comments c
on p.id = c.post_id
where p.is_deleted = false
group by p.id;

delimiter //

create procedure sp_add_user(
    in a varchar(50),
    in b varchar(255),
    in c varchar(100)
)
begin

    if exists (
        select *
        from users
        where email = c
    )
    then

        signal sqlstate '45000'
        set message_text = 'Email da duoc su dung';

    else

        insert into users(username,password,email)
        values(a,b,c);

    end if;

end //

create procedure sp_create_post(
    in x int,
    in y text,
    out z int
)
begin

    insert into posts(user_id,content)
    values(x,y);

    set z = last_insert_id();

end //

create procedure sp_get_friends(
    in x int,
    in y int,
    in z int
)
begin

    select
        u.id,
        u.username,
        u.email
    from friends f
    join users u
    on f.friend_id = u.id
    where f.user_id = x
    and f.status = 'accepted'
    limit y offset z;

end //

delimiter ;
call sp_add_user('khanh','123456','khanh@gmail.com');
set @id_post = 0;
call sp_create_post(1,'new post',@id_post);
select @id_post;
call sp_get_friends(1,10,0);
select * from view_user_info;
select * from view_post_statistics;